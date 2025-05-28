package com.bubtec.dpvcontrolapp.ui.components

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.bubtec.dpvcontrolapp.wifi.WifiConnectionState

@Composable
fun WifiStatusCard(
    connectionState: WifiConnectionState,
    targetSsid: String,
    onConnectClick: () -> Unit
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .padding(16.dp)
    ) {
        Column(
            modifier = Modifier
                .padding(16.dp)
                .fillMaxWidth()
        ) {
            Text(
                text = "WiFi Connection",
                style = MaterialTheme.typography.titleMedium
            )
            
            Spacer(modifier = Modifier.height(8.dp))
            
            when (connectionState) {
                is WifiConnectionState.Connected -> {
                    Text(
                        text = "Connected to $targetSsid",
                        color = MaterialTheme.colorScheme.primary
                    )
                }
                is WifiConnectionState.WrongNetwork -> {
                    Column {
                        Text(
                            text = "Connected to wrong network: ${connectionState.currentSsid}",
                            color = MaterialTheme.colorScheme.error
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        Button(
                            onClick = onConnectClick,
                            colors = ButtonDefaults.buttonColors(
                                containerColor = MaterialTheme.colorScheme.primary
                            )
                        ) {
                            Text("Connect to $targetSsid")
                        }
                    }
                }
                WifiConnectionState.Disconnected -> {
                    Column {
                        Text(
                            text = "Not connected to WiFi",
                            color = MaterialTheme.colorScheme.error
                        )
                        Spacer(modifier = Modifier.height(8.dp))
                        Button(
                            onClick = onConnectClick,
                            colors = ButtonDefaults.buttonColors(
                                containerColor = MaterialTheme.colorScheme.primary
                            )
                        ) {
                            Text("Connect to $targetSsid")
                        }
                    }
                }
            }
        }
    }
} 