package com.edgehax.conference.flutter_conference_demo

import android.os.Bundle
import com.edgehax.conference.flutter_conference_demo.channel.PlatformChannelManager
import dagger.hilt.android.AndroidEntryPoint
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import javax.inject.Inject

@AndroidEntryPoint
class MainActivity: FlutterFragmentActivity() {

    @Inject
    lateinit var channelManager: PlatformChannelManager

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channelManager.setupChannels(this, flutterEngine)
    }
}
