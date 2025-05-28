package com.bubtec.dpvcontrolapp

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.ui.Modifier
import com.bubtec.dpvcontrolapp.ui.DPVControlApp
import com.bubtec.dpvcontrolapp.ui.theme.DarkBlueColorScheme
import com.bubtec.dpvcontrolapp.wifi.WifiConnectionManager

class MainActivity : ComponentActivity() {
    private lateinit var wifiManager: WifiConnectionManager

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        wifiManager = WifiConnectionManager(this)

        setContent {
            MaterialTheme(
                colorScheme = DarkBlueColorScheme
            ) {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = MaterialTheme.colorScheme.background
                ) {
                    DPVControlApp(wifiManager)
                }
            }
        }
    }

    override fun onResume() {
        super.onResume()
        wifiManager.checkWifiConnection()
    }

    override fun onDestroy() {
        super.onDestroy()
        wifiManager.disconnect()
    }
}
