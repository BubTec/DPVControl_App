package com.bubtec.dpvcontrol

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiNetworkSpecifier
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var joinCallback: ConnectivityManager.NetworkCallback? = null
    private var pendingJoin: MethodChannel.Result? = null
    private var joinedNetwork: Network? = null
    private var joinedSsid: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AppUpdates(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dpvcontrol/network")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "bindWifi" -> bindWifi(result)
                    "releaseWifi" -> {
                        val cm = connectivity()
                        releaseJoin(cm)
                        cm.bindProcessToNetwork(null)
                        result.success(null)
                    }
                    "joinWifi" -> joinWifi(
                        call.argument<String>("ssid"),
                        call.argument<String>("password"),
                        result
                    )
                    "scanWifi" -> scanWifi(result)
                    else -> result.notImplemented()
                }
            }
    }

    private var pendingScan: MethodChannel.Result? = null

    // Lists nearby WiFi names so the user can pick the DPV network.
    // Needs location permission (Android requirement for scan results).
    private fun scanWifi(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            pendingScan?.success(null)
            pendingScan = result
            requestPermissions(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION), SCAN_REQUEST)
            return
        }
        runScan(result)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        if (requestCode == SCAN_REQUEST) {
            val pending = pendingScan
            pendingScan = null
            if (pending != null) {
                if (grantResults.isNotEmpty() &&
                    grantResults[0] == PackageManager.PERMISSION_GRANTED
                ) {
                    runScan(pending)
                } else {
                    pending.success(null)
                }
            }
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    @Suppress("DEPRECATION")
    private fun runScan(result: MethodChannel.Result) {
        val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
        var done = false
        lateinit var receiver: BroadcastReceiver

        fun finish() {
            if (done) return
            done = true
            try {
                unregisterReceiver(receiver)
            } catch (_: IllegalArgumentException) {
            }
            try {
                // One entry per name: strongest signal, and whether it needs a password.
                val networks = wm.scanResults
                    .filter { it.SSID.isNotEmpty() }
                    .sortedByDescending { it.level }
                    .distinctBy { it.SSID }
                    .map {
                        val caps = it.capabilities
                        val secure = caps.contains("WPA") || caps.contains("RSN") ||
                            caps.contains("SAE") || caps.contains("WEP")
                        mapOf("ssid" to it.SSID, "secure" to secure)
                    }
                result.success(networks)
            } catch (e: SecurityException) {
                result.success(null)
            }
        }

        receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) = finish()
        }
        val filter = IntentFilter(WifiManager.SCAN_RESULTS_AVAILABLE_ACTION)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(receiver, filter)
        }
        // Scans are throttled by Android; fall back to the cached results.
        if (!wm.startScan()) finish()
        Handler(Looper.getMainLooper()).postDelayed({ finish() }, 6000)
    }

    companion object {
        private const val SCAN_REQUEST = 4711
    }


    private fun connectivity() =
        getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager

    private fun releaseJoin(cm: ConnectivityManager) {
        val callback = joinCallback
        joinCallback = null
        callback?.let {
            try {
                cm.unregisterNetworkCallback(it)
            } catch (_: IllegalArgumentException) {
            }
        }
        val pending = pendingJoin
        pendingJoin = null
        pending?.success(false)
        joinedNetwork = null
        joinedSsid = null
    }

    /**
     * Routes the app's traffic through WiFi. The DPV access point has no
     * internet; without this Android may send app traffic over mobile data and
     * the device is unreachable. Never touches an active join request: its
     * connection only lives as long as that request is registered.
     */
    @Suppress("DEPRECATION")
    private fun bindWifi(result: MethodChannel.Result) {
        val cm = connectivity()
        val joined = joinedNetwork
        if (joined != null) {
            cm.bindProcessToNetwork(joined)
            result.success(true)
            return
        }
        val wifi = cm.allNetworks.firstOrNull {
            cm.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        }
        if (wifi != null) cm.bindProcessToNetwork(wifi)
        result.success(wifi != null)
    }

    /**
     * The app joins the given WiFi itself (Android 10+). Android shows a system
     * dialog for the first connection of a network.
     */
    private fun joinWifi(ssid: String?, password: String?, result: MethodChannel.Result) {
        val cm = connectivity()
        if (ssid.isNullOrEmpty() || Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            result.success(false)
            return
        }
        val existing = joinedNetwork
        if (existing != null && joinedSsid == ssid) {
            cm.bindProcessToNetwork(existing)
            result.success(true)
            return
        }
        releaseJoin(cm)

        val spec = WifiNetworkSpecifier.Builder().setSsid(ssid)
        if (!password.isNullOrEmpty()) spec.setWpa2Passphrase(password)
        val request = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .setNetworkSpecifier(spec.build())
            .build()

        val callback = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                runOnUiThread {
                    if (joinCallback !== this) return@runOnUiThread
                    joinedNetwork = network
                    joinedSsid = ssid
                    cm.bindProcessToNetwork(network)
                    val pending = pendingJoin
                    pendingJoin = null
                    pending?.success(true)
                }
            }

            override fun onUnavailable() {
                runOnUiThread {
                    if (joinCallback === this) releaseJoin(cm)
                }
            }

            override fun onLost(network: Network) {
                runOnUiThread {
                    if (joinCallback === this && network == joinedNetwork) {
                        joinedNetwork = null
                        joinedSsid = null
                        cm.bindProcessToNetwork(null)
                    }
                }
            }
        }
        joinCallback = callback
        pendingJoin = result
        try {
            cm.requestNetwork(request, callback, 15000)
            Handler(Looper.getMainLooper()).postDelayed({
                if (joinCallback === callback && pendingJoin != null) releaseJoin(cm)
            }, 15000)
        } catch (e: SecurityException) {
            releaseJoin(cm)
        }
    }

    override fun onDestroy() {
        val cm = connectivity()
        releaseJoin(cm)
        cm.bindProcessToNetwork(null)
        super.onDestroy()
    }
}
