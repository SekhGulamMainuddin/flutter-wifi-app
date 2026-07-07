package com.edgehax.conference.flutter_conference_demo.models

import com.google.gson.annotations.SerializedName

data class DeviceState(
    val tick: Int? = null,
    val status: String? = null,
    val uptime: Long? = null,
    val leds: List<Boolean>? = null
)

data class CommandRequest(
    val cmd: Int,
    val index: Int? = null,
    val state: Int? = null,
    val payload: String? = null
)

data class BasicResponse(
    val ok: Boolean = false,
    val status: String? = null
)
