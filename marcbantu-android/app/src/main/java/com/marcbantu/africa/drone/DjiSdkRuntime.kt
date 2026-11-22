package com.marcbantu.africa.drone

import android.content.Context
import android.util.Log
import dji.sdk.keyvalue.key.BatteryKey
import dji.sdk.keyvalue.key.CameraKey
import dji.sdk.keyvalue.key.FlightControllerKey
import dji.sdk.keyvalue.key.ProductKey
import dji.sdk.keyvalue.key.RemoteControllerKey
import dji.v5.common.error.IDJIError
import dji.v5.common.register.DJISDKInitEvent
import dji.v5.common.register.InitSettings
import dji.v5.common.register.SDKLinKMode
import dji.v5.manager.SDKManager
import dji.v5.manager.KeyManager
import dji.v5.manager.interfaces.SDKManagerCallback
import dji.open.pilot.client.manager.ServerState
import dji.v5.network.DJINetworkManager
import dji.v5.et.create
import dji.v5.et.listen
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

data class DjiTelemetryState(
    val keyConfigured: Boolean = false,
    val initializing: Boolean = false,
    val registering: Boolean = false,
    val registered: Boolean = false,
    val registrationError: String? = null,
    val remoteControllerConnected: Boolean? = null,
    val connected: Boolean = false,
    val productId: Int? = null,
    val aircraftModel: String? = null,
    val flightMode: String? = null,
    val latitude: Double? = null,
    val longitude: Double? = null,
    val altitudeMeters: Double? = null,
    val headingDegrees: Double? = null,
    val batteryPercent: Int? = null,
    val recordingVideo: Boolean? = null,
)

object DjiSdkRuntime {
    private const val TAG = "DjiSdkRuntime"
    private val listenerOwner = Any()
    private val remoteControllerListenerOwner = Any()
    private val mutableState = MutableStateFlow(DjiTelemetryState())
    val state: StateFlow<DjiTelemetryState> = mutableState.asStateFlow()

    @Volatile
    private var initStarted = false
    @Volatile
    private var registrationRequested = false
    @Volatile
    private var telemetryListening = false
    @Volatile
    private var remoteControllerListening = false

    fun initialize(context: Context, apiKey: String) {
        if (apiKey.isBlank()) {
            mutableState.update { it.copy(keyConfigured = false) }
            Log.i(TAG, "DJI SDK not initialized: no App Key is configured")
            return
        }
        if (initStarted) return

        synchronized(this) {
            if (initStarted) return
            initStarted = true
        }
        mutableState.update {
            it.copy(keyConfigured = true, initializing = true, registrationError = null)
        }

        SDKManager.getInstance().init(
            context.applicationContext,
            InitSettings(SDKLinKMode.LOCAL),
            object : SDKManagerCallback {
                override fun onRegisterSuccess() {
                    Log.i(TAG, "DJI SDK registration succeeded")
                    registrationRequested = false
                    mutableState.update {
                        it.copy(initializing = false, registering = false, registered = true, registrationError = null)
                    }
                    startRemoteControllerListener()
                }

                override fun onRegisterFailure(error: IDJIError) {
                    Log.e(TAG, "DJI SDK registration failed: $error")
                    registrationRequested = false
                    mutableState.update {
                        it.copy(
                            initializing = false,
                            registering = false,
                            registered = false,
                            registrationError = error.toString(),
                        )
                    }
                }

                override fun onProductDisconnect(productId: Int) {
                    Log.i(TAG, "DJI aircraft disconnected: $productId")
                    stopTelemetryListeners()
                    mutableState.update {
                        it.copy(
                            connected = false,
                            productId = null,
                            aircraftModel = null,
                            flightMode = null,
                            latitude = null,
                            longitude = null,
                            altitudeMeters = null,
                            headingDegrees = null,
                            batteryPercent = null,
                            recordingVideo = null,
                        )
                    }
                }

                override fun onProductConnect(productId: Int) {
                    Log.i(TAG, "DJI aircraft connected: $productId")
                    mutableState.update { it.copy(connected = true, productId = productId) }
                    startTelemetryListeners()
                }

                override fun onProductChanged(productId: Int) {
                    Log.i(TAG, "DJI product changed: $productId")
                    mutableState.update { it.copy(productId = productId) }
                }

                override fun onInitProcess(event: DJISDKInitEvent, totalProcess: Int) {
                    Log.i(TAG, "DJI SDK initialization: $event ($totalProcess)")
                    if (event == DJISDKInitEvent.INITIALIZE_COMPLETE) requestRegistration()
                }

                @Deprecated("Deprecated in DJI MSDK")
                override fun onDatabaseDownloadProgress(current: Long, total: Long) = Unit

                override fun onRemoteServerStateUpdated(serverState: ServerState) = Unit

                override fun onRemoteServerCompatibleError(error: IDJIError) {
                    Log.e(TAG, "DJI SDK server compatibility error: $error")
                    mutableState.update {
                        it.copy(registrationError = "SDK/server compatibility error: $error")
                    }
                }
            },
        )

        DJINetworkManager.getInstance().addNetworkStatusListener { isAvailable ->
            if (isAvailable && initStarted && !SDKManager.getInstance().isRegistered) {
                requestRegistration()
            }
        }
    }

    fun retryRegistration() {
        if (mutableState.value.keyConfigured && initStarted && !SDKManager.getInstance().isRegistered) {
            requestRegistration()
        }
    }

    private fun requestRegistration() {
        if (registrationRequested || SDKManager.getInstance().isRegistered) return
        registrationRequested = true
        mutableState.update { it.copy(initializing = false, registering = true, registrationError = null) }
        SDKManager.getInstance().registerApp()
    }

    private fun startTelemetryListeners() {
        if (telemetryListening) return
        telemetryListening = true

        ProductKey.KeyProductType.create().listen(listenerOwner) { productType ->
            mutableState.update { it.copy(aircraftModel = productType?.toString()) }
        }
        FlightControllerKey.KeyAircraftLocation3D.create().listen(listenerOwner) { location ->
            if (location != null) {
                mutableState.update {
                    it.copy(
                        latitude = location.latitude,
                        longitude = location.longitude,
                        altitudeMeters = location.altitude,
                    )
                }
            }
        }
        FlightControllerKey.KeyAltitude.create().listen(listenerOwner) { altitude ->
            if (altitude != null) mutableState.update { it.copy(altitudeMeters = altitude) }
        }
        FlightControllerKey.KeyCompassHeading.create().listen(listenerOwner) { heading ->
            if (heading != null) mutableState.update { it.copy(headingDegrees = heading) }
        }
        FlightControllerKey.KeyFlightMode.create().listen(listenerOwner) { mode ->
            mutableState.update { it.copy(flightMode = mode?.toString()) }
        }
        BatteryKey.KeyChargeRemainingInPercent.create().listen(listenerOwner) { percent ->
            if (percent != null) mutableState.update { it.copy(batteryPercent = percent) }
        }
        CameraKey.KeyIsRecording.create().listen(listenerOwner) { recording ->
            mutableState.update { it.copy(recordingVideo = recording) }
        }
    }

    private fun startRemoteControllerListener() {
        if (remoteControllerListening) return
        remoteControllerListening = true
        RemoteControllerKey.KeyConnection.create().listen(remoteControllerListenerOwner) { connected ->
            mutableState.update { it.copy(remoteControllerConnected = connected) }
        }
    }

    private fun stopTelemetryListeners() {
        if (!telemetryListening) return
        KeyManager.getInstance().cancelListen(listenerOwner)
        telemetryListening = false
    }
}
