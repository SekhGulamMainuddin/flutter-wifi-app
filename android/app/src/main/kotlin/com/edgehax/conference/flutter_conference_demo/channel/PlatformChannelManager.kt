package com.edgehax.conference.flutter_conference_demo.channel

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.edgehax.conference.flutter_conference_demo.datasource.RemoteDataSource
import com.edgehax.conference.flutter_conference_demo.repository.ConnectionRepository
import com.edgehax.conference.flutter_conference_demo.service.DeviceForegroundService
import com.google.gson.Gson
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class PlatformChannelManager @Inject constructor(
    private val dataSource: RemoteDataSource,
    private val connectionRepository: ConnectionRepository,
    private val gson: Gson
) {
    private val METHOD_CHANNEL = "com.edgehax.conference/methods"
    private val EVENT_CHANNEL = "com.edgehax.conference/events"
    private val scope = CoroutineScope(Dispatchers.Main + Job())
    private val mainHandler = Handler(Looper.getMainLooper())

    fun setupChannels(context: Context, flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "connect" -> {
                    val ip = call.argument<String>("ip")
                    if (ip != null) {
                        // Request notification permission on Android 13+
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            if (ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS)
                                != PackageManager.PERMISSION_GRANTED) {
                                if (context is Activity) {
                                    ActivityCompat.requestPermissions(
                                        context as Activity,
                                        arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                        1001
                                    )
                                }
                            }
                        }

                        val serviceIntent = Intent(context, DeviceForegroundService::class.java).apply {
                            putExtra("IP_ADDRESS", ip)
                        }
                        if (Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
                            context.startForegroundService(serviceIntent)
                        } else {
                            context.startService(serviceIntent)
                        }
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGS", "IP address required", null)
                    }
                }
                "disconnect" -> {
                    val serviceIntent = Intent(context, DeviceForegroundService::class.java)
                    context.stopService(serviceIntent)
                    dataSource.disconnect()
                    result.success(null)
                }
                "turnAllOn" -> {
                    scope.launch {
                        try {
                            dataSource.sendCommand(cmd = 3)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                }
                "turnAllOff" -> {
                    scope.launch {
                        try {
                            dataSource.sendCommand(cmd = 4)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                }
                "toggleLed" -> {
                    val index = call.argument<Int>("index")
                    if (index != null) {
                        scope.launch {
                            try {
                                dataSource.sendCommand(cmd = 5, index = index)
                                result.success(null)
                            } catch (e: Exception) {
                                result.error("ERROR", e.message, null)
                            }
                        }
                    } else {
                        result.error("INVALID_ARGS", "Index required", null)
                    }
                }
                "enableBlink" -> {
                    scope.launch {
                        try {
                            dataSource.setBlink(cmd = 1)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                }
                "disableBlink" -> {
                    scope.launch {
                        try {
                            dataSource.setBlink(cmd = 0)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("ERROR", e.message, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                private var job: Job? = null
                
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    job = scope.launch {
                        launch {
                            connectionRepository.isConnected.collect { connected ->
                                mainHandler.post {
                                    events?.success(mapOf("type" to "connection", "connected" to connected))
                                }
                            }
                        }
                        launch {
                            connectionRepository.deviceState.collect { state ->
                                mainHandler.post {
                                    val stateMap = mutableMapOf<String, Any>("type" to "state")
                                    state.status?.let { stateMap["status"] = it }
                                    state.uptime?.let { stateMap["uptime"] = it }
                                    state.leds?.let { stateMap["leds"] = it }
                                    events?.success(stateMap)
                                }
                            }
                        }
                    }
                }

                override fun onCancel(arguments: Any?) {
                    job?.cancel()
                    job = null
                }
            }
        )
    }
}
