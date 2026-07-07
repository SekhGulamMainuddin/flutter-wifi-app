package com.edgehax.conference.flutter_conference_demo.service

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.widget.RemoteViews
import androidx.core.app.NotificationCompat
import com.edgehax.conference.flutter_conference_demo.R
import com.edgehax.conference.flutter_conference_demo.datasource.RemoteDataSource
import com.edgehax.conference.flutter_conference_demo.models.DeviceState
import com.edgehax.conference.flutter_conference_demo.repository.ConnectionRepository
import dagger.hilt.android.AndroidEntryPoint
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.collectLatest
import kotlinx.coroutines.flow.combine
import javax.inject.Inject

@AndroidEntryPoint
class DeviceForegroundService : Service() {

    @Inject
    lateinit var dataSource: RemoteDataSource

    @Inject
    lateinit var connectionRepository: ConnectionRepository

    private val serviceScope = CoroutineScope(Dispatchers.IO + Job())
    private val CHANNEL_ID = "DeviceForegroundServiceChannel"
    private val NOTIFICATION_ID = 1

    private val gpioPins = intArrayOf(40, 41, 42, 43, 44)

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(NOTIFICATION_ID, buildExpandedNotification(false, DeviceState()))

        // Reactively update notification when state changes
        serviceScope.launch {
            combine(
                connectionRepository.isConnected,
                connectionRepository.deviceState
            ) { connected, state ->
                Pair(connected, state)
            }.collectLatest { (connected, state) ->
                val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                manager.notify(NOTIFICATION_ID, buildExpandedNotification(connected, state))
            }
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val ip = intent?.getStringExtra("IP_ADDRESS")
        if (ip != null) {
            dataSource.connect(ip)
        }
        return START_STICKY
    }

    override fun onDestroy() {
        dataSource.disconnect()
        serviceScope.cancel()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun buildExpandedNotification(connected: Boolean, state: DeviceState): Notification {
        val expandedView = RemoteViews(packageName, R.layout.notification_expanded)

        // Update status text
        val statusText = if (connected) "● Connected — ${state.status ?: "ready"}" else "○ Disconnected"
        expandedView.setTextViewText(R.id.tv_status, statusText)

        // Update uptime
        val uptimeSeconds = (state.uptime ?: 0) / 1000
        expandedView.setTextViewText(R.id.tv_uptime, "Uptime: ${uptimeSeconds}s")

        // Update LED status dots
        val ledIds = intArrayOf(
            R.id.led_status_0, R.id.led_status_1, R.id.led_status_2,
            R.id.led_status_3, R.id.led_status_4
        )
        for (i in ledIds.indices) {
            val isOn = state.leds?.getOrNull(i) == true
            val symbol = if (isOn) "●" else "○"
            expandedView.setTextViewText(ledIds[i], "GP${gpioPins[i]} $symbol")
            expandedView.setTextColor(
                ledIds[i],
                if (isOn) 0xFF448AFF.toInt() else 0xFF666666.toInt()
            )
        }

        // Wire button PendingIntents
        expandedView.setOnClickPendingIntent(R.id.btn_all_on, makePendingIntent(NotificationActionReceiver.ACTION_ALL_ON))
        expandedView.setOnClickPendingIntent(R.id.btn_all_off, makePendingIntent(NotificationActionReceiver.ACTION_ALL_OFF))
        expandedView.setOnClickPendingIntent(R.id.btn_blink, makePendingIntent(NotificationActionReceiver.ACTION_BLINK_TOGGLE))

        for (i in 0..2) {
            expandedView.setOnClickPendingIntent(
                when (i) {
                    0 -> R.id.btn_led_0
                    1 -> R.id.btn_led_1
                    else -> R.id.btn_led_2
                },
                makeLedPendingIntent(i)
            )
        }

        // Launch app intent
        val launchIntent = PendingIntent.getActivity(
            this, 0,
            packageManager.getLaunchIntentForPackage(packageName),
            PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("ESP32 Controller")
            .setContentText(if (connected) "Connected" else "Disconnected")
            .setCustomBigContentView(expandedView)
            .setContentIntent(launchIntent)
            .setOngoing(true)
            .setStyle(NotificationCompat.DecoratedCustomViewStyle())
            .build()
    }

    private fun makePendingIntent(action: String): PendingIntent {
        val intent = Intent(this, NotificationActionReceiver::class.java).apply {
            this.action = action
        }
        return PendingIntent.getBroadcast(
            this,
            action.hashCode(),
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun makeLedPendingIntent(ledIndex: Int): PendingIntent {
        val intent = Intent(this, NotificationActionReceiver::class.java).apply {
            action = NotificationActionReceiver.ACTION_TOGGLE_LED
            putExtra(NotificationActionReceiver.EXTRA_LED_INDEX, ledIndex)
        }
        return PendingIntent.getBroadcast(
            this,
            1000 + ledIndex,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                CHANNEL_ID,
                "Device Connection Service",
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(serviceChannel)
        }
    }
}
