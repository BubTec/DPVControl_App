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
    val api = remember { DPVControlApi.create() }
    var status by remember { mutableStateOf<StatusResponse?>(null) }
    var errorMessage by remember { mutableStateOf<String?>(null) }

    LaunchedEffect(Unit) {
        try {
            status = api.getStatus()
            errorMessage = null
        } catch (e: Exception) {
            errorMessage = "Failed to load status: ${e.message}"
        }
    }

    if (errorMessage != null) {
        Text(errorMessage!!)
    } else if (status == null) {
        Text("Loading status...")
    } else {
        Column(modifier = Modifier.padding(16.dp)) {
            Text("Uptime: ${status!!.uptime} s")
            Text("Battery Voltage: ${status!!.batteryVoltage} V")
            Text("Battery Level: ${status!!.batteryLevel} %")
            Text("Motor Temperature: ${status!!.tempMotor} °C")
            Text("Mosfet Temperature: ${status!!.tempMosfet} °C")
            Text("Current: ${status!!.current} A")
            Text("RPM: ${status!!.rpm}")
            Text("Duty Cycle: ${status!!.dutyCycle} %")
            Text("Leak Sensor State: ${status!!.leakSensorState}")
            Text("LED State: ${status!!.ledState}")
        }
    }
}

package com.bubtec.dpvcontrolapp.ui

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Text
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.bubtec.dpvcontrolapp.api.DPVControlApi
import com.bubtec.dpvcontrolapp.api.StatusResponse
import kotlinx.coroutines.launch

@Composable
fun DataScreen() {
    val api = remember { DPVControlApi.create() }
    var dataList by remember { mutableStateOf<List<String>>(emptyList()) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    val coroutineScope = rememberCoroutineScope()

    LaunchedEffect(Unit) {
        coroutineScope.launch {
            try {
                // Placeholder: Replace with actual API call for data list
                // For now, simulate with dummy data
                dataList = listOf("Data item 1", "Data item 2", "Data item 3")
                errorMessage = null
            } catch (e: Exception) {
                errorMessage = "Failed to load data: ${e.message}"
            }
        }
    }

    if (errorMessage != null) {
        Text(errorMessage!!, modifier = Modifier.padding(16.dp))
    } else if (dataList.isEmpty()) {
        Text("Loading data...", modifier = Modifier.padding(16.dp))
    } else {
        LazyColumn(modifier = Modifier.padding(16.dp)) {
            items(dataList) { item ->
                Text(item, modifier = Modifier.padding(vertical = 4.dp))
            }
        }
    }
}


import androidx.compose.foundation.layout.*
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.github.mikephil.charting.charts.LineChart
import com.github.mikephil.charting.components.XAxis
import com.github.mikephil.charting.data.Entry
import com.github.mikephil.charting.data.LineData
import com.github.mikephil.charting.data.LineDataSet
import androidx.compose.ui.viewinterop.AndroidView

@Composable
fun ChartsScreen() {
    // Sample data for chart
    val entries = listOf(
        Entry(0f, 1f),
        Entry(1f, 3f),
        Entry(2f, 2f),
        Entry(3f, 5f),
        Entry(4f, 4f)
    )

    val dataSet = LineDataSet(entries, "Sample Data")
    dataSet.color = android.graphics.Color.BLUE
    dataSet.valueTextColor = android.graphics.Color.BLACK

    val lineData = LineData(dataSet)

    AndroidView(
        factory = { context ->
            LineChart(context).apply {
                this.data = lineData
                this.description.isEnabled = false
                this.xAxis.position = XAxis.XAxisPosition.BOTTOM
                this.axisRight.isEnabled = false
                this.invalidate()
            }
        },
        modifier = Modifier
            .fillMaxWidth()
            .height(300.dp)
            .padding(16.dp)
    )
}


import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.bubtec.dpvcontrolapp.api.DPVControlApi
import kotlinx.coroutines.launch

@Composable
fun RemoteControlScreen() {
    val api = remember { DPVControlApi.create() }
    var motorOn by remember { mutableStateOf(false) }
    var lampOn by remember { mutableStateOf(false) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    val coroutineScope = rememberCoroutineScope()

    Column(modifier = Modifier.padding(16.dp)) {
        Text("Remote Control", style = MaterialTheme.typography.titleLarge)
        Spacer(modifier = Modifier.height(16.dp))

        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Button(onClick = {
                coroutineScope.launch {
                    try {
                        api.toggleMotor()
                        motorOn = !motorOn
                        errorMessage = null
                    } catch (e: Exception) {
                        errorMessage = "Failed to toggle motor: ${e.message}"
                    }
                }
            }) {
                Text(if (motorOn) "Motor ON" else "Motor OFF")
            }

            Button(onClick = {
                coroutineScope.launch {
                    try {
                        api.toggleLamp()
                        lampOn = !lampOn
                        errorMessage = null
                    } catch (e: Exception) {
                        errorMessage = "Failed to toggle lamp: ${e.message}"
                    }
                }
            }) {
                Text(if (lampOn) "Lamp ON" else "Lamp OFF")
            }
        }

        if (errorMessage != null) {
            Spacer(modifier = Modifier.height(16.dp))
            Text(errorMessage!!, color = MaterialTheme.colorScheme.error)
        }
    }
}


@Composable
fun SettingsScreen() {
    Text("Settings Screen - to be implemented")
}

@Composable
fun InfoScreen() {
    Text("Info Screen - to be implemented")
}
