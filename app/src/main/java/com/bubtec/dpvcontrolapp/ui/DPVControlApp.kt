package com.bubtec.dpvcontrolapp.ui

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import com.bubtec.dpvcontrolapp.api.*
import com.github.mikephil.charting.charts.LineChart
import com.github.mikephil.charting.components.XAxis
import com.github.mikephil.charting.data.Entry
import com.github.mikephil.charting.data.LineData
import com.github.mikephil.charting.data.LineDataSet
import kotlinx.coroutines.launch

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DPVControlApp() {
    val tabs = listOf("Status", "Data", "Sessions", "Remote", "Settings", "Info")
    var selectedTabIndex by remember { mutableStateOf(0) }

    Scaffold(
        topBar = {
            CenterAlignedTopAppBar(
                title = { Text("DPVControl v2.0") },
                colors = TopAppBarDefaults.centerAlignedTopAppBarColors(
                    containerColor = MaterialTheme.colorScheme.primaryContainer
                )
            )
        }
    ) { padding ->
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
                2 -> SessionsScreen()
                3 -> RemoteControlScreen()
                4 -> SettingsScreen()
                5 -> InfoScreen()
            }
        }
    }
}

@Composable
fun StatusScreen() {
    val api = remember { DPVControlApi.create() }
    var status by remember { mutableStateOf<SystemStatus?>(null) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    var isLoading by remember { mutableStateOf(true) }

    LaunchedEffect(Unit) {
        try {
            status = api.getStatus()
            errorMessage = null
        } catch (e: Exception) {
            errorMessage = "Failed to load status: ${e.message}"
        } finally {
            isLoading = false
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
            .verticalScroll(rememberScrollState())
    ) {
        if (isLoading) {
            Box(
                modifier = Modifier.fillMaxWidth(),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator()
            }
        } else if (errorMessage != null) {
            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer)
            ) {
                Text(
                    text = errorMessage!!,
                    modifier = Modifier.padding(16.dp),
                    color = MaterialTheme.colorScheme.onErrorContainer
                )
            }
        } else if (status != null) {
            Card(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = "System Status",
                        style = MaterialTheme.typography.headlineSmall,
                        fontWeight = FontWeight.Bold
                    )
                    Spacer(modifier = Modifier.height(16.dp))
                    
                    StatusItem("Uptime", "${status!!.uptime / 1000} seconds")
                    StatusItem("Total Uptime", "${status!!.totalUptime} seconds")
                    StatusItem("Data Points", "${status!!.dataPoints}")
                    StatusItem("Data Logger", if (status!!.isDataloggerRunning) "Running" else "Stopped")
                    StatusItem("Front Water Sensor", if (status!!.waterSensorFront) "LEAK DETECTED" else "OK")
                    StatusItem("Back Water Sensor", if (status!!.waterSensorBack) "LEAK DETECTED" else "OK")
                    StatusItem("Left Button", if (status!!.leftButton) "Pressed" else "Released")
                    StatusItem("Right Button", if (status!!.rightButton) "Pressed" else "Released")
                    StatusItem("Lamp Level", "${status!!.lampLevel}")
                    StatusItem("Beeper", if (status!!.beeperEnabled) "Enabled" else "Disabled")
                }
            }
        }
    }
}

@Composable
fun StatusItem(label: String, value: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(text = label, fontWeight = FontWeight.Medium)
        Text(text = value)
    }
}

@Composable
fun DataScreen() {
    val api = remember { DPVControlApi.create() }
    var dataPoints by remember { mutableStateOf<List<DataPoint>>(emptyList()) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    var isLoading by remember { mutableStateOf(true) }
    var selectedCount by remember { mutableStateOf(60) }

    val coroutineScope = rememberCoroutineScope()

    fun loadData() {
        coroutineScope.launch {
            isLoading = true
            try {
                dataPoints = api.getData(count = selectedCount)
                errorMessage = null
            } catch (e: Exception) {
                errorMessage = "Failed to load data: ${e.message}"
            } finally {
                isLoading = false
            }
        }
    }

    LaunchedEffect(selectedCount) {
        loadData()
    }

    Column(modifier = Modifier.fillMaxSize().padding(16.dp)) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text("Data Points", style = MaterialTheme.typography.headlineSmall)
            
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text("Count: ")
                DropdownMenuBox(
                    selectedValue = selectedCount,
                    options = listOf(10, 30, 60, 100, 200),
                    onValueChange = { selectedCount = it }
                )
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        if (isLoading) {
            Box(
                modifier = Modifier.fillMaxWidth(),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator()
            }
        } else if (errorMessage != null) {
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer)
            ) {
                Text(
                    text = errorMessage!!,
                    modifier = Modifier.padding(16.dp),
                    color = MaterialTheme.colorScheme.onErrorContainer
                )
            }
        } else {
            LazyColumn {
                items(dataPoints) { dataPoint ->
                    DataPointCard(dataPoint)
                    Spacer(modifier = Modifier.height(8.dp))
                }
            }
        }
    }
}

@Composable
fun DataPointCard(dataPoint: DataPoint) {
    Card(modifier = Modifier.fillMaxWidth()) {
        Column(modifier = Modifier.padding(12.dp)) {
            Text(
                text = "Timestamp: ${dataPoint.timestamp}",
                style = MaterialTheme.typography.labelMedium,
                color = MaterialTheme.colorScheme.primary
            )
            Spacer(modifier = Modifier.height(8.dp))
            
            Row(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.weight(1f)) {
                    DataPointItem("Battery", "${dataPoint.batteryVoltage}V (${dataPoint.batteryLevel}%)")
                    DataPointItem("Motor Temp", "${dataPoint.tempMotor}°C")
                    DataPointItem("MOSFET Temp", "${dataPoint.tempMosfet}°C")
                    DataPointItem("Current", "${dataPoint.current}A")
                }
                Column(modifier = Modifier.weight(1f)) {
                    DataPointItem("RPM", "${dataPoint.rpm.toInt()}")
                    DataPointItem("Duty Cycle", "${dataPoint.dutyCycle}%")
                    DataPointItem("Temperature", "${dataPoint.temperature}°C")
                    DataPointItem("Humidity", "${dataPoint.humidity}%")
                }
            }
        }
    }
}

@Composable
fun DataPointItem(label: String, value: String) {
    Text(
        text = "$label: $value",
        style = MaterialTheme.typography.bodySmall,
        modifier = Modifier.padding(vertical = 2.dp)
    )
}

@Composable
fun SessionsScreen() {
    val api = remember { DPVControlApi.create() }
    var sessions by remember { mutableStateOf<List<SessionInfo>>(emptyList()) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    var isLoading by remember { mutableStateOf(true) }
    val coroutineScope = rememberCoroutineScope()

    LaunchedEffect(Unit) {
        try {
            sessions = api.getSessions()
            errorMessage = null
        } catch (e: Exception) {
            errorMessage = "Failed to load sessions: ${e.message}"
        } finally {
            isLoading = false
        }
    }

    Column(modifier = Modifier.fillMaxSize().padding(16.dp)) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text("Sessions", style = MaterialTheme.typography.headlineSmall)
            
            Button(
                onClick = {
                    coroutineScope.launch {
                        try {
                            api.deleteAllSessions()
                            sessions = api.getSessions() // Refresh list
                        } catch (e: Exception) {
                            errorMessage = "Failed to delete sessions: ${e.message}"
                        }
                    }
                },
                colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
            ) {
                Text("Delete All")
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        if (isLoading) {
            Box(
                modifier = Modifier.fillMaxWidth(),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator()
            }
        } else if (errorMessage != null) {
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer)
            ) {
                Text(
                    text = errorMessage!!,
                    modifier = Modifier.padding(16.dp),
                    color = MaterialTheme.colorScheme.onErrorContainer
                )
            }
        } else {
            LazyColumn {
                items(sessions) { session ->
                    SessionCard(session, api)
                    Spacer(modifier = Modifier.height(8.dp))
                }
            }
        }
    }
}

@Composable
fun SessionCard(session: SessionInfo, api: DPVControlApi) {
    val coroutineScope = rememberCoroutineScope()
    var isDownloading by remember { mutableStateOf(false) }

    Card(modifier = Modifier.fillMaxWidth()) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = session.displayName,
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = session.filename,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                if (session.isCurrent) {
                    Text(
                        text = "Current Session",
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.primary
                    )
                }
            }
            
            Button(
                onClick = {
                    coroutineScope.launch {
                        isDownloading = true
                        try {
                            val data = api.getSessionData(session.filename)
                            // Here you could save the data or show it in a dialog
                        } catch (e: Exception) {
                            // Handle error
                        } finally {
                            isDownloading = false
                        }
                    }
                },
                enabled = !isDownloading
            ) {
                if (isDownloading) {
                    CircularProgressIndicator(modifier = Modifier.size(16.dp))
                } else {
                    Text("Download")
                }
            }
        }
    }
}

@Composable
fun RemoteControlScreen() {
    val api = remember { DPVControlApi.create() }
    var motorSpeed by remember { mutableStateOf(0) }
    var lampLevel by remember { mutableStateOf(0) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    val coroutineScope = rememberCoroutineScope()

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Text("Remote Control", style = MaterialTheme.typography.headlineSmall)
        Spacer(modifier = Modifier.height(24.dp))

        // Motor Control
        Card(modifier = Modifier.fillMaxWidth()) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text("Motor Control", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Spacer(modifier = Modifier.height(16.dp))
                
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceEvenly
                ) {
                    Button(
                        onClick = {
                            coroutineScope.launch {
                                try {
                                    val response = api.controlMotor(MotorControlRequest("speed_up"))
                                    motorSpeed = response.currentSpeed ?: 0
                                    errorMessage = null
                                } catch (e: Exception) {
                                    errorMessage = "Motor control failed: ${e.message}"
                                }
                            }
                        }
                    ) {
                        Text("Speed Up")
                    }
                    
                    Button(
                        onClick = {
                            coroutineScope.launch {
                                try {
                                    val response = api.controlMotor(MotorControlRequest("speed_down"))
                                    motorSpeed = response.currentSpeed ?: 0
                                    errorMessage = null
                                } catch (e: Exception) {
                                    errorMessage = "Motor control failed: ${e.message}"
                                }
                            }
                        }
                    ) {
                        Text("Speed Down")
                    }
                    
                    Button(
                        onClick = {
                            coroutineScope.launch {
                                try {
                                    val response = api.controlMotor(MotorControlRequest("emergency_stop"))
                                    motorSpeed = response.currentSpeed ?: 0
                                    errorMessage = null
                                } catch (e: Exception) {
                                    errorMessage = "Motor control failed: ${e.message}"
                                }
                            }
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = MaterialTheme.colorScheme.error)
                    ) {
                        Text("STOP")
                    }
                }
                
                Spacer(modifier = Modifier.height(8.dp))
                Text("Current Speed: $motorSpeed", style = MaterialTheme.typography.bodyMedium)
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        // Lamp Control
        Card(modifier = Modifier.fillMaxWidth()) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text("Lamp Control", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Spacer(modifier = Modifier.height(16.dp))
                
                Text("Brightness Level: $lampLevel")
                Slider(
                    value = lampLevel.toFloat(),
                    onValueChange = { lampLevel = it.toInt() },
                    valueRange = 0f..10f,
                    steps = 9
                )
                
                Button(
                    onClick = {
                        coroutineScope.launch {
                            try {
                                api.controlLamp(LampControlRequest(lampLevel))
                                errorMessage = null
                            } catch (e: Exception) {
                                errorMessage = "Lamp control failed: ${e.message}"
                            }
                        }
                    },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text("Set Lamp Level")
                }
            }
        }

        if (errorMessage != null) {
            Spacer(modifier = Modifier.height(16.dp))
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer)
            ) {
                Text(
                    text = errorMessage!!,
                    modifier = Modifier.padding(16.dp),
                    color = MaterialTheme.colorScheme.onErrorContainer
                )
            }
        }
    }
}

@Composable
fun SettingsScreen() {
    val api = remember { DPVControlApi.create() }
    var settings by remember { mutableStateOf<DeviceSettings?>(null) }
    var errorMessage by remember { mutableStateOf<String?>(null) }
    var isLoading by remember { mutableStateOf(true) }
    val coroutineScope = rememberCoroutineScope()

    LaunchedEffect(Unit) {
        try {
            settings = api.getSettings()
            errorMessage = null
        } catch (e: Exception) {
            errorMessage = "Failed to load settings: ${e.message}"
        } finally {
            isLoading = false
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
            .verticalScroll(rememberScrollState())
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text("Settings", style = MaterialTheme.typography.headlineSmall)
            
            Button(
                onClick = {
                    coroutineScope.launch {
                        try {
                            api.restoreDefaultSettings()
                            settings = api.getSettings() // Reload settings
                            errorMessage = null
                        } catch (e: Exception) {
                            errorMessage = "Failed to restore defaults: ${e.message}"
                        }
                    }
                }
            ) {
                Text("Restore Defaults")
            }
        }

        Spacer(modifier = Modifier.height(16.dp))

        if (isLoading) {
            Box(
                modifier = Modifier.fillMaxWidth(),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator()
            }
        } else if (errorMessage != null) {
            Card(
                colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.errorContainer)
            ) {
                Text(
                    text = errorMessage!!,
                    modifier = Modifier.padding(16.dp),
                    color = MaterialTheme.colorScheme.onErrorContainer
                )
            }
        } else if (settings != null) {
            Card(modifier = Modifier.fillMaxWidth()) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text("Motor Settings", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                    Spacer(modifier = Modifier.height(8.dp))
                    SettingItem("Speed Steps", "${settings!!.speedSteps}")
                    SettingItem("Standby Delay", "${settings!!.standbyDelaySeconds}s")
                    SettingItem("Max Battery Power", "${settings!!.batteryPowerMax}A")
                    SettingItem("Min Speed", "${(settings!!.minSpeedPercent * 100).toInt()}%")
                    SettingItem("Max Speed RPM", "${settings!!.maxSpeedRpm.toInt()}")
                    
                    Spacer(modifier = Modifier.height(16.dp))
                    Text("Battery Settings", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                    Spacer(modifier = Modifier.height(8.dp))
                    SettingItem("Cells in Series", "${settings!!.cellsInSeries}")
                    
                    Spacer(modifier = Modifier.height(16.dp))
                    Text("WiFi Settings", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                    Spacer(modifier = Modifier.height(8.dp))
                    SettingItem("SSID", settings!!.wifiSSID)
                    SettingItem("Password", "••••••••")
                    
                    Spacer(modifier = Modifier.height(16.dp))
                    Text("System Settings", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                    Spacer(modifier = Modifier.height(8.dp))
                    SettingItem("Beeper", if (settings!!.beeperEnabled) "Enabled" else "Disabled")
                }
            }
        }
    }
}

@Composable
fun SettingItem(label: String, value: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 2.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(text = label, style = MaterialTheme.typography.bodyMedium)
        Text(text = value, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.Medium)
    }
}

@Composable
fun InfoScreen() {
    val api = remember { DPVControlApi.create() }
    var version by remember { mutableStateOf<String?>(null) }
    var errorMessage by remember { mutableStateOf<String?>(null) }

    LaunchedEffect(Unit) {
        try {
            val versionResponse = api.getVersion()
            version = versionResponse.version
            errorMessage = null
        } catch (e: Exception) {
            errorMessage = "Failed to load version: ${e.message}"
        }
    }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp)
    ) {
        Text("Information", style = MaterialTheme.typography.headlineSmall)
        Spacer(modifier = Modifier.height(24.dp))

        Card(modifier = Modifier.fillMaxWidth()) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text("DPV Control System", style = MaterialTheme.typography.titleLarge, fontWeight = FontWeight.Bold)
                Spacer(modifier = Modifier.height(16.dp))
                
                InfoItem("App Version", "2.0")
                InfoItem("Firmware Version", version ?: "Loading...")
                InfoItem("Device IP", "4.3.2.1")
                InfoItem("API Base URL", "http://4.3.2.1/")
                
                Spacer(modifier = Modifier.height(16.dp))
                Text(
                    text = "ESP32-based DPV controller with VESC motor control",
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                
                if (errorMessage != null) {
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = errorMessage!!,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.error
                    )
                }
            }
        }
    }
}

@Composable
fun InfoItem(label: String, value: String) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(vertical = 4.dp),
        horizontalArrangement = Arrangement.SpaceBetween
    ) {
        Text(text = label, fontWeight = FontWeight.Medium)
        Text(text = value)
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun DropdownMenuBox(
    selectedValue: Int,
    options: List<Int>,
    onValueChange: (Int) -> Unit
) {
    var expanded by remember { mutableStateOf(false) }

    ExposedDropdownMenuBox(
        expanded = expanded,
        onExpandedChange = { expanded = !expanded }
    ) {
        TextField(
            value = selectedValue.toString(),
            onValueChange = {},
            readOnly = true,
            trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = expanded) },
            modifier = Modifier.menuAnchor().width(100.dp)
        )
        ExposedDropdownMenu(
            expanded = expanded,
            onDismissRequest = { expanded = false }
        ) {
            options.forEach { option ->
                DropdownMenuItem(
                    text = { Text(option.toString()) },
                    onClick = {
                        onValueChange(option)
                        expanded = false
                    }
                )
            }
        }
    }
}
