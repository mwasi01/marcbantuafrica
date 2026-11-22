package com.marcbantu.africa.tractor

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.flow.collect
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.launch

enum class IsobusPgn(val value: Int, val label: String) {
    WHEEL_BASED_SPEED_AND_DISTANCE(0xFE48, "Wheel-based speed and distance"),
    GROUND_BASED_SPEED_AND_DISTANCE(0xFE49, "Ground-based speed and distance"),
    TASK_CONTROLLER_PROCESS_DATA(0xCB00, "Task Controller process data");

    companion object {
        fun from(value: Int): IsobusPgn? = entries.firstOrNull { it.value == value }
    }
}

data class CanAdapterStatus(
    val name: String,
    val connected: Boolean,
    val message: String,
)

data class ReadOnlyCanFrame(
    val identifier: Int,
    val extended: Boolean,
    val data: ByteArray,
    val capturedAtEpochMillis: Long,
)

data class ReadOnlyCanObservation(
    val pgn: IsobusPgn,
    val priority: Int,
    val sourceAddress: Int,
    val destinationAddress: Int?,
    val capturedAtEpochMillis: Long,
)

data class IsobusTelemetryState(
    val adapterName: String? = null,
    val adapterConnected: Boolean = false,
    val adapterMessage: String = "No vendor-documented read-only CAN adapter is configured.",
    val frameCounts: Map<IsobusPgn, Int> = emptyMap(),
    val recentObservations: List<ReadOnlyCanObservation> = emptyList(),
)

/** A future vendor adapter may provide receive-only frames; this API has no transmit operation. */
interface ReadOnlyCanFrameSource {
    val status: StateFlow<CanAdapterStatus>
    val frames: Flow<ReadOnlyCanFrame>
}

object IsobusTelemetryRuntime {
    private const val MAX_RECENT_OBSERVATIONS = 20
    private val mutableState = MutableStateFlow(IsobusTelemetryState())
    val state: StateFlow<IsobusTelemetryState> = mutableState.asStateFlow()

    fun updateAdapterStatus(status: CanAdapterStatus) {
        mutableState.update {
            it.copy(
                adapterName = status.name,
                adapterConnected = status.connected,
                adapterMessage = status.message,
            )
        }
    }

    fun observe(source: ReadOnlyCanFrameSource, scope: CoroutineScope): Job = scope.launch {
        updateAdapterStatus(source.status.value)
        coroutineScope {
            launch { source.status.collect(::updateAdapterStatus) }
            launch { source.frames.collect(::recordIncomingFrame) }
        }
    }

    fun recordIncomingFrame(frame: ReadOnlyCanFrame) {
        val observation = decode(frame) ?: return
        mutableState.update { current ->
            current.copy(
                frameCounts = current.frameCounts +
                    (observation.pgn to ((current.frameCounts[observation.pgn] ?: 0) + 1)),
                recentObservations = (listOf(observation) + current.recentObservations)
                    .take(MAX_RECENT_OBSERVATIONS),
            )
        }
    }

    internal fun decode(frame: ReadOnlyCanFrame): ReadOnlyCanObservation? {
        if (!frame.extended || frame.identifier !in 0..0x1FFFFFFF || frame.data.size != 8) return null

        val rawPgn = (frame.identifier ushr 8) and 0x3FFFF
        val pduFormat = (rawPgn ushr 8) and 0xFF
        val pgn = if (pduFormat < 240) rawPgn and 0x3FF00 else rawPgn
        val knownPgn = IsobusPgn.from(pgn) ?: return null

        return ReadOnlyCanObservation(
            pgn = knownPgn,
            priority = (frame.identifier ushr 26) and 0x7,
            sourceAddress = frame.identifier and 0xFF,
            destinationAddress = if (pduFormat < 240) (frame.identifier ushr 8) and 0xFF else null,
            capturedAtEpochMillis = frame.capturedAtEpochMillis,
        )
    }
}
