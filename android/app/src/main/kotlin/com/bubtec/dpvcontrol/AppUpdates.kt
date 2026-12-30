package com.bubtec.dpvcontrol

import android.content.Intent
import android.content.pm.PackageInfo
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.net.URL
import javax.net.ssl.HttpsURLConnection

internal class AppUpdates(private val activity: MainActivity, messenger: BinaryMessenger) {
    init {
        MethodChannel(
            messenger,
            "dpvcontrol/app_update",
            io.flutter.plugin.common.StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "installedVersion" -> result.success(installedPackage().versionName)
                    "latestRelease" -> result.success(latestRelease(repository(call.argument("repository"))))
                    "recentReleases" -> result.success(recentReleases(repository(call.argument("repository"))))
                    "openFirmwarePage" -> {
                        val uri = Uri.parse(call.argument<String>("url").orEmpty())
                        if (uri.scheme !in setOf("http", "https") || uri.host.isNullOrEmpty() ||
                            uri.encodedUserInfo != null || uri.path != "/update"
                        ) {
                            throw UpdateException("firmware_page_invalid", "Invalid firmware update page address.")
                        }
                        openAndroidActivity(Intent(Intent.ACTION_VIEW, uri), result, opened = true)
                    }
                    "install" -> install(
                        repository(call.argument("repository")),
                        call.argument<String>("tag").orEmpty(),
                        call.argument<Number>("size")?.toLong() ?: 0,
                        result
                    )
                    else -> result.notImplemented()
                }
            } catch (error: UpdateException) {
                result.error(error.code, error.message, error.details)
            } catch (_: IOException) {
                result.error("update_io", "Update could not be downloaded or saved.", null)
            }
        }
    }

    private fun repository(value: String?): String {
        if (value == null || !Regex("[A-Za-z0-9_-]+/[A-Za-z0-9_.-]+").matches(value)) {
            throw UpdateException("repository_invalid", "Invalid GitHub repository for app updates.")
        }
        return value
    }

    private fun internetNetwork(): Network {
        val connectivity = activity.getSystemService(ConnectivityManager::class.java)
        // The DPV access point can be bound to the process without providing Internet.
        // Open update HTTPS requests on a validated network without changing that binding.
        return (listOfNotNull(connectivity.activeNetwork) + connectivity.allNetworks)
            .firstOrNull {
                connectivity.getNetworkCapabilities(it)
                    ?.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED) == true
            } ?: throw UpdateException("no_internet", "App updates require an internet connection.")
    }

    private fun latestRelease(repository: String): String {
        return releaseRequest(repository, "releases/latest")
    }

    private fun recentReleases(repository: String): String {
        return releaseRequest(repository, "releases?per_page=10")
    }

    private fun releaseRequest(repository: String, path: String): String {
        val connection = connect(
            internetNetwork(),
            URL("https://api.github.com/repos/$repository/$path")
        )
        try {
            connection.setRequestProperty("Accept", "application/vnd.github+json")
            return when (connection.responseCode) {
                200 -> connection.inputStream.bufferedReader(Charsets.UTF_8).use { it.readText() }
                404 -> throw UpdateException("no_release", "No public app release found on GitHub.")
                else -> throw UpdateException("release_http", "GitHub update check failed.", connection.responseCode)
            }
        } finally {
            connection.disconnect()
        }
    }

    private fun install(repository: String, tag: String, size: Long, result: MethodChannel.Result) {
        if (!Regex("v\\d+\\.\\d+\\.\\d+").matches(tag) || size !in 1..MAX_APK_SIZE) {
            throw UpdateException("invalid_apk_release", "The release has no valid update APK.")
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !activity.packageManager.canRequestPackageInstalls()
        ) {
            openAndroidActivity(
                Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${activity.packageName}")),
                result,
                opened = false
            )
            return
        }

        val network = internetNetwork()
        val directory = File(activity.cacheDir, "app-update")
        directory.mkdirs()
        val apk = File(directory, "app-release.apk")
        try {
            download(network, URL("https://github.com/$repository/releases/download/$tag/app-release.apk"), apk, size)
            verifyPackage(apk)
            val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.updates", apk)
            openAndroidActivity(
                Intent(Intent.ACTION_VIEW)
                    .setDataAndType(uri, "application/vnd.android.package-archive")
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
                result,
                opened = true
            )
        } catch (error: Exception) {
            apk.delete()
            throw error
        }
    }

    private fun download(network: Network, initialUrl: URL, apk: File, expectedSize: Long) {
        var url = initialUrl
        repeat(5) {
            if (url.protocol != "https" || url.host !in APK_HOSTS ||
                url.userInfo != null || url.port !in setOf(-1, 443)
            ) {
                throw UpdateException("apk_redirect", "The APK was redirected to an unexpected address.")
            }
            val connection = connect(network, url)
            try {
                when (val status = connection.responseCode) {
                    200 -> {
                        connection.inputStream.use { input ->
                            apk.outputStream().use { output ->
                                val bytes = input.copyTo(output, expectedSize)
                                if (bytes != expectedSize) {
                                    throw UpdateException("apk_incomplete", "The APK download is incomplete or invalid.")
                                }
                            }
                        }
                        return
                    }
                    301, 302, 303, 307, 308 -> {
                        val location = connection.getHeaderField("Location")
                            ?: throw UpdateException("download_location", "Invalid download address.")
                        url = URL(url, location)
                    }
                    else -> throw UpdateException("download_http", "APK download failed.", status)
                }
            } finally {
                connection.disconnect()
            }
        }
        throw UpdateException("too_many_redirects", "Too many redirects during APK download.")
    }

    private fun java.io.InputStream.copyTo(output: java.io.OutputStream, limit: Long): Long {
        val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
        var total = 0L
        while (true) {
            val count = read(buffer)
            if (count < 0) return total
            total += count
            if (total > limit) return total
            output.write(buffer, 0, count)
        }
    }

    private fun connect(network: Network, url: URL): HttpsURLConnection =
        (network.openConnection(url) as HttpsURLConnection).apply {
            instanceFollowRedirects = false
            connectTimeout = 12_000
            readTimeout = 20_000
            setRequestProperty("User-Agent", "DPVControl-Android")
        }

    @Suppress("DEPRECATION")
    private fun installedPackage(): PackageInfo =
        activity.packageManager.getPackageInfo(activity.packageName, 0)

    @Suppress("DEPRECATION")
    private fun verifyPackage(apk: File) {
        val candidate = activity.packageManager.getPackageArchiveInfo(apk.absolutePath, 0)
        val installed = installedPackage()
        if (candidate == null || candidate.packageName != installed.packageName ||
            versionCode(candidate) <= versionCode(installed)
        ) {
            throw UpdateException("apk_not_newer", "The APK is not a newer update for this app.")
        }
        // Android verifies that the installed app and its update have compatible signatures.
    }

    @Suppress("DEPRECATION")
    private fun versionCode(info: PackageInfo): Long =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode
        else info.versionCode.toLong()

    private fun openAndroidActivity(intent: Intent, result: MethodChannel.Result, opened: Boolean) {
        activity.runOnUiThread {
            try {
                if (activity.isFinishing || activity.isDestroyed) {
                    result.error("activity_closed", "Reopen DPVControl to install the update.", null)
                } else {
                    activity.startActivity(intent)
                    result.success(opened)
                }
            } catch (_: android.content.ActivityNotFoundException) {
                result.error("activity_unavailable", "Android could not open the page or dialog.", null)
            } catch (_: SecurityException) {
                result.error("activity_blocked", "Android does not allow opening this page or dialog.", null)
            }
        }
    }

    private class UpdateException(
        val code: String,
        message: String,
        val details: Any? = null
    ) : IOException(message)

    companion object {
        private const val MAX_APK_SIZE = 200L * 1024 * 1024
        private val APK_HOSTS = setOf(
            "github.com",
            "release-assets.githubusercontent.com",
            "objects.githubusercontent.com",
        )
    }
}
