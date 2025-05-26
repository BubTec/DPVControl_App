package com.bubtec.dpvcontrolapp.api

import retrofit2.http.GET
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import retrofit2.http.Query

// Data classes for API responses

data class StatusResponse(
    val uptime: Long,
    val batteryVoltage: Float,
    val batteryLevel: Int,
    val tempMotor: Float,
    val tempMosfet: Float,
    val current: Float,
    val rpm: Int,
    val dutyCycle: Int,
    val leakSensorState: Int,
    val ledState: Int
)

interface DPVControlApi {
    @GET("/api/status")
    suspend fun getStatus(): StatusResponse

    @GET("/api/motor/toggle")
    suspend fun toggleMotor(): Unit

    @GET("/api/lamp/toggle")
    suspend fun toggleLamp(): Unit

    companion object {
        private const val BASE_URL = "http://4.3.2.1"

        fun create(): DPVControlApi {
            val retrofit = Retrofit.Builder()
                .baseUrl(BASE_URL)
                .addConverterFactory(GsonConverterFactory.create())
                .build()
            return retrofit.create(DPVControlApi::class.java)
        }
    }
}
