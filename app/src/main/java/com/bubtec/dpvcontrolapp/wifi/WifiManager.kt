package com.bubtec.dpvcontrolapp.wifi

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.wifi.WifiManager
import android.net.wifi.WifiNetworkSpecifier
import android.os.Build
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

class WifiConnectionManager(private val context: Context) {
    private val wifiManager = context.getSystemService(Context.WIFI_SERVICE) as WifiManager
    private val connectivityManager = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
    
    private val _connectionState = MutableStateFlow<WifiConnectionState>(WifiConnectionState.Disconnected)
    val connectionState: StateFlow<WifiConnectionState> = _connectionState

    private var targetSsid: String? = null
    private var networkCallback: ConnectivityManager.NetworkCallback? = null

    fun setTargetSsid(ssid: String) {
        targetSsid = ssid
        checkWifiConnection()
    }

    fun checkWifiConnection() {
        val info = wifiManager.connectionInfo
        val currentSsid = info?.ssid?.replace("\"", "") // Remove quotes from SSID
        
        if (currentSsid == targetSsid) {
            _connectionState.value = WifiConnectionState.Connected(currentSsid)
        } else {
            _connectionState.value = WifiConnectionState.WrongNetwork(currentSsid ?: "")
        }
    }

    fun connectToNetwork(ssid: String) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val specifier = WifiNetworkSpecifier.Builder()
                .setSsid(ssid)
                .build()

            val request = NetworkRequest.Builder()
                .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
                .setNetworkSpecifier(specifier)
                .build()

            networkCallback = object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) {
                    connectivityManager.bindProcessToNetwork(network)
                    _connectionState.value = WifiConnectionState.Connected(ssid)
                }

                override fun onLost(network: Network) {
                    _connectionState.value = WifiConnectionState.Disconnected
                }
            }

            connectivityManager.requestNetwork(request, networkCallback!!)
        }
    }

    fun disconnect() {
        networkCallback?.let {
            connectivityManager.unregisterNetworkCallback(it)
            networkCallback = null
        }
        _connectionState.value = WifiConnectionState.Disconnected
    }
}

sealed class WifiConnectionState {
    object Disconnected : WifiConnectionState()
    data class Connected(val ssid: String) : WifiConnectionState()
    data class WrongNetwork(val currentSsid: String) : WifiConnectionState()
} 