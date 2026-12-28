package com.bubtec.dpvcontrol

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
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
                    "bindWifi" -> bindToWifi(result)
                    else -> result.notImplemented()
                }
            }
    }

    // The DPV access point has no internet. Without this Android may keep
    // routing app traffic over mobile data and the device is unreachable.
    private fun bindToWifi(result: MethodChannel.Result) {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        wifiCallback?.let {
            try {
                cm.unregisterNetworkCallback(it)
            } catch (_: IllegalArgumentException) {
            }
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

            override fun onLost(network: Network) {
                cm.bindProcessToNetwork(null)
            }
        }
        wifiCallback = callback
        val request = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .build()
        try {
            cm.requestNetwork(request, callback)
        } catch (e: SecurityException) {
            replied = true
            result.success(false)
        }
    }

    override fun onDestroy() {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        wifiCallback?.let {
            try {
                cm.unregisterNetworkCallback(it)
            } catch (_: IllegalArgumentException) {
            }
        }
        cm.bindProcessToNetwork(null)
        super.onDestroy()
    }
}
