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
    private var wifiCallback: ConnectivityManager.NetworkCallback? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "dpvcontrol/network")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "bindWifi" -> requestWifi(null, null, result)
                    "joinWifi" -> requestWifi(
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
                val names = wm.scanResults
                    .sortedByDescending { it.level }
                    .map { it.SSID }
                    .filter { it.isNotEmpty() }
                    .distinct()
                result.success(names)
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

    private fun releaseCallback(cm: ConnectivityManager) {
        wifiCallback?.let {
            try {
                cm.unregisterNetworkCallback(it)
            } catch (_: IllegalArgumentException) {
            }
        }
        wifiCallback = null
    }

    /**
     * With [ssid] the app joins that WiFi itself (Android 10+, system dialog on
     * first use). Without it the process is bound to the current WiFi.
     * The DPV access point has no internet; without binding Android may keep
     * routing app traffic over mobile data and the device is unreachable.
     */
    private fun requestWifi(ssid: String?, password: String?, result: MethodChannel.Result) {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        releaseCallback(cm)

        val builder = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
        if (!ssid.isNullOrEmpty()) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
                result.success(false)
                return
            }
            val spec = WifiNetworkSpecifier.Builder().setSsid(ssid)
            if (!password.isNullOrEmpty()) spec.setWpa2Passphrase(password)
            builder.setNetworkSpecifier(spec.build())
        }

        var replied = false
        val callback = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                cm.bindProcessToNetwork(network)
                if (!replied) {
                    replied = true
                    runOnUiThread { result.success(true) }
                }
            }

            override fun onUnavailable() {
                if (!replied) {
                    replied = true
                    runOnUiThread { result.success(false) }
                }
            }

            override fun onLost(network: Network) {
                cm.bindProcessToNetwork(null)
            }
        }
        wifiCallback = callback
        try {
            if (ssid.isNullOrEmpty()) {
                cm.requestNetwork(builder.build(), callback)
            } else {
                cm.requestNetwork(builder.build(), callback, 45000)
            }
        } catch (e: SecurityException) {
            replied = true
            result.success(false)
        }
    }

    override fun onDestroy() {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        releaseCallback(cm)
        cm.bindProcessToNetwork(null)
        super.onDestroy()
    }
}
