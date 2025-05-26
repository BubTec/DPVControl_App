package com.bubtec.dpvcontrolapp.api

import retrofit2.http.*
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor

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
    val rpm: Float,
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
    val action: String,
    val speed: Int? = null
)

data class LampControlRequest(
    val level: Int
)

data class BeeperRequest(
    val enabled: Boolean
)

interface DPVControlApi {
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

    companion object {
        private const val BASE_URL = "http://4.3.2.1/"

        fun create(): DPVControlApi {
            val logging = HttpLoggingInterceptor()
            logging.setLevel(HttpLoggingInterceptor.Level.BODY)

            val client = OkHttpClient.Builder()
                .addInterceptor(logging)
                .build()

            val retrofit = Retrofit.Builder()
                .baseUrl(BASE_URL)
                .client(client)
                .addConverterFactory(GsonConverterFactory.create())
                .build()
            return retrofit.create(DPVControlApi::class.java)
        }
    }
}
