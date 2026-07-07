package com.edgehax.conference.flutter_conference_demo.service

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.edgehax.conference.flutter_conference_demo.datasource.RemoteDataSource
import dagger.hilt.android.AndroidEntryPoint
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import javax.inject.Inject

@AndroidEntryPoint
class NotificationActionReceiver : BroadcastReceiver() {

    @Inject
    lateinit var dataSource: RemoteDataSource

    companion object {
        const val ACTION_ALL_ON = "com.edgehax.conference.ACTION_ALL_ON"
        const val ACTION_ALL_OFF = "com.edgehax.conference.ACTION_ALL_OFF"
        const val ACTION_BLINK_TOGGLE = "com.edgehax.conference.ACTION_BLINK_TOGGLE"
        const val ACTION_TOGGLE_LED = "com.edgehax.conference.ACTION_TOGGLE_LED"
        const val EXTRA_LED_INDEX = "LED_INDEX"
    }

    private val scope = CoroutineScope(Dispatchers.IO)

    override fun onReceive(context: Context?, intent: Intent?) {
        when (intent?.action) {
            ACTION_ALL_ON -> {
                scope.launch {
                    try { dataSource.sendCommand(cmd = 3) } catch (_: Exception) {}
                }
            }
            ACTION_ALL_OFF -> {
                scope.launch {
                    try { dataSource.sendCommand(cmd = 4) } catch (_: Exception) {}
                }
            }
            ACTION_BLINK_TOGGLE -> {
                scope.launch {
                    // Toggle blink (cmd 2 = toggle on ESP32)
                    try { dataSource.setBlink(cmd = 2) } catch (_: Exception) {}
                }
            }
            ACTION_TOGGLE_LED -> {
                val index = intent.getIntExtra(EXTRA_LED_INDEX, -1)
                if (index >= 0) {
                    scope.launch {
                        try { dataSource.sendCommand(cmd = 5, index = index) } catch (_: Exception) {}
                    }
                }
            }
        }
    }
}
