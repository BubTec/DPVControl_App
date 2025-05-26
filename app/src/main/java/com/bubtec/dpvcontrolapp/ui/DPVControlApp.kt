package com.bubtec.dpvcontrolapp.ui

import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.material3.windowsizeclass.ExperimentalMaterial3WindowSizeClassApi
import androidx.compose.material3.windowsizeclass.calculateWindowSizeClass
import androidx.compose.ui.platform.LocalContext
import androidx.compose.material3.windowsizeclass.WindowSizeClass
import androidx.compose.material3.windowsizeclass.WindowWidthSizeClass
import androidx.compose.foundation.layout.*
import androidx.compose.material3.TabRow
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp

@OptIn(ExperimentalMaterial3WindowSizeClassApi::class)
@Composable
fun DPVControlApp() {
    val windowSizeClass = calculateWindowSizeClass(LocalContext.current as android.app.Activity)
    val tabs = listOf("Status", "Data", "Charts", "Remote", "Settings", "Info")
    var selectedTabIndex by remember { mutableStateOf(0) }

    Scaffold(
        topBar = {
            CenterAlignedTopAppBar(
                title = { Text("DPVControl") }
            )
        },
        content = { padding ->
            Column(modifier = Modifier.padding(padding)) {
                TabRow(selectedTabIndex = selectedTabIndex) {
                    tabs.forEachIndexed { index, title ->
                        Tab(
                            selected = selectedTabIndex == index,
                            onClick = { selectedTabIndex = index },
                            text = { Text(title) }
                        )
                    }
                }
                Spacer(modifier = Modifier.height(8.dp))
                when (selectedTabIndex) {
                    0 -> StatusScreen()
                    1 -> DataScreen()
                    2 -> ChartsScreen()
                    3 -> RemoteControlScreen()
                    4 -> SettingsScreen()
                    5 -> InfoScreen()
                }
            }
        }
    )
}

// Placeholder composables for each tab
@Composable
fun StatusScreen() {
    Text("Status Screen - to be implemented")
}

@Composable
fun DataScreen() {
    Text("Data Screen - to be implemented")
}

@Composable
fun ChartsScreen() {
    Text("Charts Screen - to be implemented")
}

@Composable
fun RemoteControlScreen() {
    Text("Remote Control Screen - to be implemented")
}

@Composable
fun SettingsScreen() {
    Text("Settings Screen - to be implemented")
}

@Composable
fun InfoScreen() {
    Text("Info Screen - to be implemented")
}
