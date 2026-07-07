package com.edgehax.conference.flutter_conference_demo.repository

import com.edgehax.conference.flutter_conference_demo.models.DeviceState
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ConnectionRepository @Inject constructor() {
    private val _isConnected = MutableStateFlow(false)
    val isConnected: StateFlow<Boolean> = _isConnected.asStateFlow()

    private val _deviceState = MutableStateFlow(DeviceState())
    val deviceState: StateFlow<DeviceState> = _deviceState.asStateFlow()

    private val _currentIp = MutableStateFlow<String?>(null)
    val currentIp: StateFlow<String?> = _currentIp.asStateFlow()

    fun updateConnection(connected: Boolean) {
        _isConnected.value = connected
    }

    fun updateState(state: DeviceState) {
        _deviceState.value = state
    }

    fun setIp(ip: String) {
        _currentIp.value = ip
    }
}
