package com.edgehax.conference.flutter_conference_demo.datasource

import com.edgehax.conference.flutter_conference_demo.models.BasicResponse
import com.edgehax.conference.flutter_conference_demo.models.CommandRequest
import com.edgehax.conference.flutter_conference_demo.models.DeviceState
import com.edgehax.conference.flutter_conference_demo.repository.ConnectionRepository
import com.google.gson.Gson
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import okhttp3.*
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import java.util.concurrent.TimeUnit
import javax.inject.Inject
import javax.inject.Singleton
import retrofit2.http.Body
import retrofit2.http.POST

interface RestDataSource {
    @POST("/api/command")
    suspend fun sendCommand(@Body req: CommandRequest): BasicResponse
    
    @POST("/api/blink")
    suspend fun setBlink(@Body req: CommandRequest): BasicResponse
}

@Singleton
class RemoteDataSource @Inject constructor(
    private val connectionRepository: ConnectionRepository,
    private val client: OkHttpClient,
    private val gson: Gson
) {
    private var webSocket: WebSocket? = null
    private var retrofit: RestDataSource? = null
    private val scope = CoroutineScope(Dispatchers.IO)

    fun connect(ip: String) {
        connectionRepository.setIp(ip)
        
        retrofit = Retrofit.Builder()
            .baseUrl("http://$ip/")
            .client(client)
            .addConverterFactory(GsonConverterFactory.create(gson))
            .build()
            .create(RestDataSource::class.java)

        val request = Request.Builder()
            .url("ws://$ip:81/")
            .build()

        webSocket?.cancel()
        webSocket = client.newWebSocket(request, object : WebSocketListener() {
            override fun onOpen(webSocket: WebSocket, response: Response) {
                connectionRepository.updateConnection(true)
            }

            override fun onMessage(webSocket: WebSocket, text: String) {
                try {
                    val state = gson.fromJson(text, DeviceState::class.java)
                    connectionRepository.updateState(state)
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }

            override fun onClosed(webSocket: WebSocket, code: Int, reason: String) {
                connectionRepository.updateConnection(false)
            }

            override fun onFailure(webSocket: WebSocket, t: Throwable, response: Response?) {
                connectionRepository.updateConnection(false)
            }
        })
    }

    fun disconnect() {
        webSocket?.cancel()
        webSocket = null
        connectionRepository.updateConnection(false)
    }

    suspend fun sendCommand(cmd: Int, index: Int? = null, state: Int? = null) {
        retrofit?.sendCommand(CommandRequest(cmd = cmd, index = index, state = state))
    }

    suspend fun setBlink(cmd: Int) {
        retrofit?.setBlink(CommandRequest(cmd = cmd))
    }
}
