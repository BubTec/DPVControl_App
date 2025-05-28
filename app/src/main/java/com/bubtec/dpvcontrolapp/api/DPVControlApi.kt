package com.bubtec.dpvcontrolapp.api

import retrofit2.http.*
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import android.content.Context
import android.net.wifi.WifiManager
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow

// Data classes for API responses

data class SystemStatus(
    val uptime: Long,
    val totalUptime: Long,
    val dataPoints: Int,
    val isDataloggerRunning: Boolean,
    val waterSensorFront: Boolean,
    val waterSensorBack: Boolean,
    val leftButton: Boolean,
    val rightButton: Boolean,
    val lampLevel: Int,
    val beeperEnabled: Boolean
)

data class DataPoint(
    val timestamp: Long,
    val tempMotor: Float,
    val tempMosfet: Float,
    val batteryVoltage: Float,
    val current: Float,
    val avgMotorCurrent: Float,
    val eRPM: Float,
    val dutyCycle: Float,
    val temperature: Float,
    val humidity: Float,
    val batteryLevel: Int,
    val leakSensorState: Int,
    val ledState: Int,
    val totalUptime: Long
)

data class DeviceSettings(
    // Motor and Speed Settings
    val speedSteps: Int,
    val standbyDelaySeconds: Int,
    val batteryPowerMax: Int,
    val minSpeedPercent: Float,
    val maxSpeedRpm: Float,
    val speedUpTimeMs: Int,
    val speedDownTimeMs: Int,
    val maxTimeOverloadedMs: Int,
    
    // Jam Detection
    val jamMin: Float,
    val jamDetectionThreshold: Float,
    
    // Battery Settings
    val cellsInSeries: Int,
    
    // LED Bar Settings
    val ledBarNum: Int,
    val ledBarBrightness: Int,
    val ledBarBrightnessSecond: Int,
    val ledFrequency: Int,
    
    // Lamp Settings
    val lampMaxLevels: Int,
    val lampBrightness: List<Int>,
    
    // WiFi Settings
    val wifiSSID: String,
    val wifiPassword: String,
    
    // System Settings
    val beeperEnabled: Boolean,
    val standbyBlinkStartMinutes: Int,
    val standbyBlinkDurationSeconds: Int
)

data class SessionInfo(
    val filename: String,
    val displayName: String,
    val sessionNumber: String,
    val splitInfo: String,
    val isCurrent: Boolean
)

data class ApiResponse(
    val success: Boolean,
    val message: String? = null,
    val currentSpeed: Int? = null,
    val motorState: String? = null,
    val level: Int? = null,
    val enabled: Boolean? = null,
    val deleted: Int? = null,
    val error: String? = null
)

data class VersionResponse(
    val version: String
)

data class MotorControlRequest(
    val action: String? = null,
    val speed: Int? = null,
    val enabled: Boolean = false
)

data class LampControlRequest(
    val level: Int,
    val enabled: Boolean = true
)

data class BeeperRequest(
    val enabled: Boolean
)

class DPVControlApi private constructor(context: Context) {
    private val _baseUrl = MutableStateFlow("http://192.168.4.1/")
    val baseUrl: StateFlow<String> = _baseUrl

    private val logging = HttpLoggingInterceptor().apply {
        setLevel(HttpLoggingInterceptor.Level.BODY)
    }

    private val client = OkHttpClient.Builder()
        .addInterceptor(logging)
        .build()

    private var retrofit = createRetrofit()

    private fun createRetrofit(): Retrofit {
        return Retrofit.Builder()
            .baseUrl(baseUrl.value)
            .client(client)
            .addConverterFactory(GsonConverterFactory.create())
            .build()
    }

    fun updateBaseUrl(newUrl: String) {
        _baseUrl.value = newUrl
        retrofit = createRetrofit()
    }

    private val api: DPVControlApiService by lazy {
        retrofit.create(DPVControlApiService::class.java)
    }

    suspend fun getStatus() = api.getStatus()
    suspend fun getData(count: Int? = null, range: String? = null) = api.getData(count, range)
    suspend fun getTripLog() = api.getTripLog()
    suspend fun getSettings() = api.getSettings()
    suspend fun updateSettings(settings: DeviceSettings) = api.updateSettings(settings)
    suspend fun restoreDefaultSettings() = api.restoreDefaultSettings()
    suspend fun updateBeeper(request: BeeperRequest) = api.updateBeeper(request)
    suspend fun getSessions() = api.getSessions()
    suspend fun getSessionData(session: String) = api.getSessionData(session)
    suspend fun controlMotor(request: MotorControlRequest) = api.controlMotor(request)
    suspend fun controlLamp(request: LampControlRequest) = api.controlLamp(request)
    suspend fun getVersion() = api.getVersion()
    suspend fun deleteAllSessions() = api.deleteAllSessions()
    suspend fun rebootSystem() = api.rebootSystem()
    suspend fun getSessionCsv(session: String) = api.getSessionCsv(session)

    companion object {
        @Volatile private var instance: DPVControlApi? = null

        fun getInstance(context: Context): DPVControlApi {
            return instance ?: synchronized(this) {
                instance ?: DPVControlApi(context).also { instance = it }
            }
        }
    }
}

interface DPVControlApiService {
    @GET("/api/status")
    suspend fun getStatus(): SystemStatus

    @GET("/api/data")
    suspend fun getData(
        @Query("count") count: Int? = null,
        @Query("range") range: String? = null
    ): List<DataPoint>

    @GET("/api/trip-log")
    suspend fun getTripLog(): List<DataPoint>

    @GET("/api/settings")
    suspend fun getSettings(): DeviceSettings

    @POST("/api/settings")
    suspend fun updateSettings(@Body settings: DeviceSettings): ApiResponse

    @POST("/api/settings/restore")
    suspend fun restoreDefaultSettings(): ApiResponse

    @POST("/api/beeper")
    suspend fun updateBeeper(@Body request: BeeperRequest): ApiResponse

    @GET("/api/sessions")
    suspend fun getSessions(): List<SessionInfo>

    @GET("/api/session-data")
    suspend fun getSessionData(@Query("session") session: String): List<DataPoint>

    @POST("/api/motor")
    suspend fun controlMotor(@Body request: MotorControlRequest): ApiResponse

    @POST("/api/lamp")
    suspend fun controlLamp(@Body request: LampControlRequest): ApiResponse

    @GET("/api/version")
    suspend fun getVersion(): VersionResponse

    @POST("/api/delete-all-sessions")
    suspend fun deleteAllSessions(): ApiResponse

    @POST("/api/reboot")
    suspend fun rebootSystem(): ApiResponse

    @GET("/api/session-csv")
    suspend fun getSessionCsv(@Query("session") session: String): String
}
