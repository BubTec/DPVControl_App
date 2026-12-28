package com.bubtec.dpvcontrol

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiNetworkSpecifier
import android.os.Build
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
                    else -> result.notImplemented()
                }
            }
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
