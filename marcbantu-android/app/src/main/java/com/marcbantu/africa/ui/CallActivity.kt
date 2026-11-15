package com.marcbantu.africa.ui

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import androidx.activity.ComponentActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.lifecycle.lifecycleScope
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.s
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import org.webrtc.AudioSource
import org.webrtc.AudioTrack
import org.webrtc.Camera2Enumerator
import org.webrtc.CameraVideoCapturer
import org.webrtc.DataChannel
import org.webrtc.DefaultVideoDecoderFactory
import org.webrtc.DefaultVideoEncoderFactory
import org.webrtc.EglBase
import org.webrtc.IceCandidate
import org.webrtc.MediaConstraints
import org.webrtc.MediaStream
import org.webrtc.MediaStreamTrack
import org.webrtc.PeerConnection
import org.webrtc.PeerConnectionFactory
import org.webrtc.RtpReceiver
import org.webrtc.RtpTransceiver
import org.webrtc.SdpObserver
import org.webrtc.SessionDescription
import org.webrtc.SurfaceTextureHelper
import org.webrtc.SurfaceViewRenderer
import org.webrtc.VideoSource
import org.webrtc.VideoTrack

/**
 * Native voice and video call screen backed by WebRTC.
 *
 * Signalling uses the existing Worker endpoints in routes/calls.py:
 *   POST /api/calls                     create a ringing call
 *   GET  /api/calls/{id}                poll state, offer, answer, candidates
 *   POST /api/calls/{id}/offer|answer   SDP exchange
 *   POST /api/calls/{id}/ice            candidate exchange (single candidate)
 *   POST /api/calls/{id}/accept|reject|end
 *   GET  /api/calls/turn-credentials    STUN/TURN servers
 *
 * The caller creates the offer and polls for the answer. The callee, once
 * accepted, polls for the offer, sets it and answers. ICE candidates are
 * posted one at a time and polled from the other side's array.
 */
class CallActivity : ComponentActivity(), PeerConnection.Observer {

    companion object {
        const val EXTRA_CALL_ID = "call_id"
        const val EXTRA_PEER_ID = "peer_id"
        const val EXTRA_PEER_NAME = "peer_name"
        const val EXTRA_IS_CALLER = "is_caller"
        const val EXTRA_VIDEO = "video"

        /** Prevents the poller from launching a second screen for the same ring. */
        @Volatile
        var active: Boolean = false

        fun launch(ctx: Context, callId: Int, peerId: Int, peerName: String, isCaller: Boolean, video: Boolean) {
            val intent = Intent(ctx, CallActivity::class.java).apply {
                putExtra(EXTRA_CALL_ID, callId)
                putExtra(EXTRA_PEER_ID, peerId)
                putExtra(EXTRA_PEER_NAME, peerName)
                putExtra(EXTRA_IS_CALLER, isCaller)
                putExtra(EXTRA_VIDEO, video)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            }
            ctx.startActivity(intent)
        }
    }

    private var callId: Int = -1
    private var peerId: Int = 0
    private var peerName: String = "Farmer"
    private var isCaller: Boolean = true
    private var wantsVideo: Boolean = false

    private lateinit var eglBase: EglBase
    private var factory: PeerConnectionFactory? = null
    private var pc: PeerConnection? = null
    private var audioSource: AudioSource? = null
    private var audioTrack: AudioTrack? = null
    private var videoSource: VideoSource? = null
    private var videoTrack: VideoTrack? = null
    private var capturer: CameraVideoCapturer? = null
    private var helper: SurfaceTextureHelper? = null

    private var remoteView: SurfaceViewRenderer? = null
    private var localView: SurfaceViewRenderer? = null
    private var status: TextView? = null
    private var acceptBar: LinearLayout? = null
    private var avatar: TextView? = null
    private var timerText: TextView? = null
    private var timerJob: Job? = null
    private var timerStartedAt: Long = 0L

    private var remoteDescriptionSet = false
    private var answerSent = false
    private var appliedCandidates = 0
    private var ended = false
    private var muted = false
    private var speakerOn = false
    private var frontCamera = true

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        callId = intent.getIntExtra(EXTRA_CALL_ID, -1)
        peerId = intent.getIntExtra(EXTRA_PEER_ID, 0)
        peerName = intent.getStringExtra(EXTRA_PEER_NAME) ?: "Farmer"
        isCaller = intent.getBooleanExtra(EXTRA_IS_CALLER, true)
        wantsVideo = intent.getBooleanExtra(EXTRA_VIDEO, false)
        active = true

        buildUi()
        if (!hasPermissions()) {
            ActivityCompat.requestPermissions(
                this,
                arrayOf(Manifest.permission.CAMERA, Manifest.permission.RECORD_AUDIO),
                REQ_PERMS,
            )
        } else {
            begin()
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_PERMS) {
            if (hasPermissions()) begin() else {
                setStatus("Camera and microphone permission are required to call")
            }
        }
    }

    private fun hasPermissions(): Boolean =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED &&
            (!wantsVideo || ContextCompat.checkSelfPermission(this, Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED)

    // ------------------------------------------------------------------ UI
    private fun buildUi() {
        val root = FrameLayout(this).apply {
            background = GradientDrawable(
                GradientDrawable.Orientation.TOP_BOTTOM,
                intArrayOf(0xFF14261E.toInt(), 0xFF07100C.toInt()),
            )
        }

        remoteView = SurfaceViewRenderer(this).apply {
            layoutParams = FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT)
        }
        root.addView(remoteView)

        localView = SurfaceViewRenderer(this).apply {
            layoutParams = FrameLayout.LayoutParams(dp(96), dp(128), Gravity.TOP or Gravity.END).apply {
                topMargin = dp(56); rightMargin = dp(12)
            }
            setEnableHardwareScaler(true)
        }
        if (wantsVideo) root.addView(localView)

        // Avatar, shown for voice calls where there is no remote video.
        avatar = TextView(this).apply {
            text = peerName.trim().take(1).uppercase().ifBlank { "?" }
            setTextColor(Color.WHITE)
            textSize = 46f
            gravity = Gravity.CENTER
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(0xFF2F5D3A.toInt())
                setStroke(dp(2), 0xFF5F9E6E.toInt())
            }
            layoutParams = FrameLayout.LayoutParams(dp(124), dp(124), Gravity.CENTER)
            visibility = if (wantsVideo) View.GONE else View.VISIBLE
        }
        root.addView(avatar)

        // Name and duration.
        val header = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.TOP or Gravity.CENTER_HORIZONTAL,
            ).apply { topMargin = dp(28) }
        }
        header.addView(TextView(this).apply {
            text = peerName
            setTextColor(Color.WHITE)
            textSize = 21f
            gravity = Gravity.CENTER
        })
        timerText = TextView(this).apply {
            text = if (isCaller) "Calling…" else "Incoming call"
            setTextColor(0xFFB8C7BF.toInt())
            textSize = 15f
            gravity = Gravity.CENTER
            setPadding(0, dp(6), 0, 0)
        }
        header.addView(timerText)
        root.addView(header)

        // A quiet line for connection hints, below the timer.
        status = TextView(this).apply {
            setTextColor(0x99FFFFFF.toInt())
            textSize = 13f
            gravity = Gravity.CENTER
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL,
            ).apply { bottomMargin = dp(150) }
        }
        root.addView(status)

        acceptBar = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            visibility = if (isCaller) View.GONE else View.VISIBLE
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL,
            ).apply { bottomMargin = dp(150) }
            addView(circleButton("\u2715", 0xFFC0392B.toInt(), 68) { reject() })
            addView(circleButton("\u2713", 0xFF1E7D34.toInt(), 68) { acceptIncoming() })
        }
        root.addView(acceptBar)

        val controls = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
            layoutParams = FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL,
            ).apply { bottomMargin = dp(48) }
            addView(circleButton("\uD83C\uDFA4", 0xFF25463A.toInt()) { toggleMute() })
            addView(circleButton("\uD83D\uDD0A", 0xFF25463A.toInt()) { toggleSpeaker() })
            if (wantsVideo) addView(circleButton("\u21BA", 0xFF25463A.toInt()) { switchCamera() })
            addView(circleButton("\u2715", 0xFFC0392B.toInt(), 68) { hangUp() })
        }
        root.addView(controls)

        setContentView(root)
        setStatus(if (isCaller) "Connecting…" else "Ringing")
    }

    /** A round control button; the shape does most of the visual work. */
    private fun circleButton(icon: String, bgColor: Int, size: Int = 60, onClick: () -> Unit): Button =
        Button(this).apply {
            text = icon
            textSize = 21f
            setTextColor(Color.WHITE)
            isAllCaps = false
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(bgColor)
            }
            stateListAnimator = null
            setOnClickListener { onClick() }
            layoutParams = LinearLayout.LayoutParams(dp(size), dp(size)).apply {
                marginStart = dp(10)
                marginEnd = dp(10)
            }
        }

    private fun dp(v: Int): Int = (v * resources.displayMetrics.density).toInt()

    private fun setStatus(text: String) {
        runOnUiThread { status?.text = text }
    }

    // -------------------------------------------------------------- timer
    private fun startTimer() {
        if (timerJob != null) return
        timerStartedAt = System.currentTimeMillis()
        timerJob = lifecycleScope.launch {
            while (true) {
                val secs = (System.currentTimeMillis() - timerStartedAt) / 1000
                timerText?.text = formatDuration(secs)
                delay(1000)
            }
        }
    }

    private fun formatDuration(seconds: Long): String {
        val h = seconds / 3600
        val m = (seconds % 3600) / 60
        val s = seconds % 60
        return if (h > 0) String.format("%d:%02d:%02d", h, m, s)
        else String.format("%02d:%02d", m, s)
    }

    // ------------------------------------------------------------ lifecycle
    private fun begin() {
        if (!initWebRtc()) return
        // Opening the call screen means the ring has done its job.
        CallNotifications.clearIncoming(this)
        CallService.start(this, peerName, wantsVideo)
        lifecycleScope.launch {
            if (isCaller) createCall() else setStatus("Waiting for you to accept")
        }
    }

    private fun initWebRtc(): Boolean {
        return try {
            PeerConnectionFactory.initialize(
                PeerConnectionFactory.InitializationOptions.builder(applicationContext)
                    .setEnableInternalTracer(false)
                    .createInitializationOptions()
            )
            eglBase = EglBase.create()
            remoteView?.init(eglBase.eglBaseContext, null)
            localView?.init(eglBase.eglBaseContext, null)
            localView?.setMirror(true)

            val encoder = DefaultVideoEncoderFactory(eglBase.eglBaseContext, true, true)
            val decoder = DefaultVideoDecoderFactory(eglBase.eglBaseContext)
            factory = PeerConnectionFactory.builder()
                .setVideoEncoderFactory(encoder)
                .setVideoDecoderFactory(decoder)
                .createPeerConnectionFactory()
            true
        } catch (e: Throwable) {
            ActivityLog.e("call", "WebRTC init failed", e)
            setStatus("Calling is unavailable on this device")
            false
        }
    }

    private suspend fun iceServers(): List<PeerConnection.IceServer> {
        val servers = mutableListOf<PeerConnection.IceServer>()
        val res = Api.get("/api/calls/turn-credentials", cache = false)
        val arr = res.obj?.arr("iceServers") ?: emptyList()
        for (s in arr) {
            // urls is an array of strings, not of objects
            val urlsArr = s.optJSONArray("urls")
            val urls = if (urlsArr != null) {
                (0 until urlsArr.length()).map { urlsArr.optString(it) }.filter { it.isNotBlank() }
            } else {
                listOf(s.s("urls")).filter { it.isNotBlank() }
            }
            if (urls.isEmpty()) continue
            val builder = PeerConnection.IceServer.builder(urls)
            s.s("username").takeIf { it.isNotBlank() }?.let { builder.setUsername(it) }
            s.s("credential").takeIf { it.isNotBlank() }?.let { builder.setPassword(it) }
            servers.add(builder.createIceServer())
        }
        if (servers.isEmpty()) {
            servers.add(PeerConnection.IceServer.builder("stun:stun.l.google.com:19302").createIceServer())
        }
        return servers
    }

    private suspend fun createPeerConnection() {
        val config = PeerConnection.RTCConfiguration(iceServers()).apply {
            bundlePolicy = PeerConnection.BundlePolicy.MAXBUNDLE
            rtcpMuxPolicy = PeerConnection.RtcpMuxPolicy.REQUIRE
        }
        pc = factory?.createPeerConnection(config, this)

        audioSource = factory?.createAudioSource(MediaConstraints())
        audioTrack = factory?.createAudioTrack("audio0", audioSource)
        audioTrack?.let { pc?.addTrack(it, listOf("stream0")) }

        if (wantsVideo) {
            val enumerator = Camera2Enumerator(this)
            val name = enumerator.deviceNames.firstOrNull { enumerator.isFrontFacing(it) } ?: enumerator.deviceNames.firstOrNull()
            capturer = name?.let { enumerator.createCapturer(it, null) }
            videoSource = factory?.createVideoSource(false)
            helper = SurfaceTextureHelper.create("CaptureThread", eglBase.eglBaseContext)
            videoSource?.let { src ->
                capturer?.initialize(helper, applicationContext, src.capturerObserver)
                capturer?.startCapture(640, 480, 24)
                videoTrack = factory?.createVideoTrack("video0", src)
                videoTrack?.addSink(localView)
                videoTrack?.let { pc?.addTrack(it, listOf("stream0")) }
            }
        }
    }

    // -------------------------------------------------------------- caller
    private suspend fun createCall() {
        if (callId <= 0) {
            val res = Api.post("/api/calls", JSONObject().apply {
                put("callee_id", peerId)
                put("call_type", if (wantsVideo) "video" else "voice")
            })
            if (!res.ok) {
                setStatus(res.error ?: "Could not start the call")
                finishSoon()
                return
            }
            callId = res.obj?.optInt("call_id", -1) ?: -1
            ActivityLog.d("call", "created call $callId for peer $peerId")
        }
        createPeerConnection()
        setStatus("Calling $peerName…")
        createOffer()
        pollLoop()
    }

    private fun createOffer() {
        val constraints = MediaConstraints().apply {
            mandatory.add(MediaConstraints.KeyValuePair("OfferToReceiveAudio", "true"))
            mandatory.add(MediaConstraints.KeyValuePair("OfferToReceiveVideo", if (wantsVideo) "true" else "false"))
        }
        pc?.createOffer(object : SimpleSdpObserver() {
            override fun onCreateSuccess(desc: SessionDescription) {
                pc?.setLocalDescription(SimpleSdpObserver(), desc)
                lifecycleScope.launch {
                    val res = Api.post("/api/calls/$callId/offer", JSONObject().put("sdp", desc.description))
                    if (!res.ok) setStatus(res.error ?: "Could not send the offer")
                    else ActivityLog.d("call", "offer sent for $callId")
                }
            }
        }, constraints)
    }

    // -------------------------------------------------------------- callee
    private fun acceptIncoming() {
        acceptBar?.visibility = android.view.View.GONE
        lifecycleScope.launch {
            val res = Api.post("/api/calls/$callId/accept")
            if (!res.ok) {
                setStatus(res.error ?: "Could not accept")
                return@launch
            }
            createPeerConnection()
            setStatus("Connecting…")
            pollLoop()
        }
    }

    private fun reject() {
        lifecycleScope.launch {
            Api.post("/api/calls/$callId/reject")
            cleanupAndFinish()
        }
    }

    // -------------------------------------------------------------- polling
    private fun pollLoop() {
        lifecycleScope.launch {
            var ticks = 0
            while (!ended && ticks < 900) {   // ~30 minutes
                ticks++
                val res = Api.get("/api/calls/$callId", cache = false)
                val call = res.obj
                if (call != null) {
                    when (call.s("status")) {
                        "rejected" -> { setStatus("Call declined"); cleanupAndFinish(); return@launch }
                        "ended", "missed", "failed" -> { setStatus("Call ended"); cleanupAndFinish(); return@launch }
                    }
                    if (isCaller) {
                        if (!remoteDescriptionSet && call.s("answer").isNotBlank()) {
                            applyAnswer(call.s("answer"))
                        }
                    } else if (!remoteDescriptionSet && call.s("offer").isNotBlank()) {
                        applyOfferAndAnswer(call.s("offer"))
                    }
                    if (remoteDescriptionSet) {
                        setStatus("Connected · ${call.i("duration_seconds")}s")
                        applyRemoteCandidates(call)
                    }
                }
                delay(2000)
            }
        }
    }

    private fun applyAnswer(sdp: String) {
        remoteDescriptionSet = true
        pc?.setRemoteDescription(SimpleSdpObserver(), SessionDescription(SessionDescription.Type.ANSWER, sdp))
    }

    private fun applyOfferAndAnswer(sdp: String) {
        remoteDescriptionSet = true
        pc?.setRemoteDescription(object : SimpleSdpObserver() {
            override fun onSetSuccess() {
                val constraints = MediaConstraints().apply {
                    mandatory.add(MediaConstraints.KeyValuePair("OfferToReceiveAudio", "true"))
                    mandatory.add(MediaConstraints.KeyValuePair("OfferToReceiveVideo", if (wantsVideo) "true" else "false"))
                }
                pc?.createAnswer(object : SimpleSdpObserver() {
                    override fun onCreateSuccess(desc: SessionDescription) {
                        pc?.setLocalDescription(SimpleSdpObserver(), desc)
                        if (!answerSent) {
                            answerSent = true
                            lifecycleScope.launch {
                                Api.post("/api/calls/$callId/answer", JSONObject().put("sdp", desc.description))
                            }
                        }
                    }
                }, constraints)
            }
        }, SessionDescription(SessionDescription.Type.OFFER, sdp))
    }

    private fun applyRemoteCandidates(call: org.json.JSONObject) {
        val field = if (isCaller) "callee_candidates" else "caller_candidates"
        val raw = call.s(field)
        if (raw.isBlank()) return
        val arr = runCatching { JSONArray(raw) }.getOrNull() ?: return
        while (appliedCandidates < arr.length()) {
            val c = arr.optJSONObject(appliedCandidates) ?: break
            pc?.addIceCandidate(IceCandidate(c.optString("sdpMid"), c.optInt("sdpMLineIndex"), c.optString("candidate")))
            appliedCandidates++
        }
    }

    // ---------------------------------------------------------- PeerObserver
    override fun onIceCandidate(candidate: IceCandidate) {
        lifecycleScope.launch {
            Api.post("/api/calls/$callId/ice", JSONObject().put("candidate", JSONObject().apply {
                put("candidate", candidate.sdp)
                put("sdpMid", candidate.sdpMid)
                put("sdpMLineIndex", candidate.sdpMLineIndex)
            }))
        }
    }

    override fun onIceCandidatesRemoved(candidates: Array<out IceCandidate>) {}
    override fun onSignalingChange(state: PeerConnection.SignalingState) {}
    override fun onIceConnectionChange(state: PeerConnection.IceConnectionState) {
        if (state == PeerConnection.IceConnectionState.CONNECTED) {
            runOnUiThread {
                avatar?.visibility = View.GONE
                startTimer()
                status?.text = ""
            }
            CallNotifications.stopRinging()
        }
        setStatus(
            when (state) {
                PeerConnection.IceConnectionState.CONNECTED -> ""
                PeerConnection.IceConnectionState.DISCONNECTED -> "Reconnecting…"
                PeerConnection.IceConnectionState.FAILED -> "Call failed"
                else -> status?.text?.toString() ?: ""
            }
        )
    }

    override fun onIceConnectionReceivingChange(receiving: Boolean) {}
    override fun onIceGatheringChange(state: PeerConnection.IceGatheringState) {}

    // This WebRTC build reports media through the legacy stream callbacks.
    override fun onAddStream(stream: MediaStream) {
        runOnUiThread { stream.videoTracks.firstOrNull()?.addSink(remoteView) }
    }

    override fun onRemoveStream(stream: MediaStream) {}
    override fun onDataChannel(channel: DataChannel) {}
    override fun onRenegotiationNeeded() {}

    // ------------------------------------------------------------- controls
    private fun toggleMute() {
        muted = !muted
        audioTrack?.setEnabled(!muted)
        ActivityLog.d("call", "mute=$muted")
    }

    private fun toggleSpeaker() {
        speakerOn = !speakerOn
        runCatching {
            val am = getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
            @Suppress("DEPRECATION")
            am.isSpeakerphoneOn = speakerOn
        }
        setStatus(if (speakerOn) "Speaker on" else "Speaker off")
    }

    private fun switchCamera() {
        (capturer as? CameraVideoCapturer)?.switchCamera(null)
        frontCamera = !frontCamera
        localView?.setMirror(frontCamera)
    }

    private fun hangUp() {
        lifecycleScope.launch {
            if (callId > 0) Api.post("/api/calls/$callId/end")
            cleanupAndFinish()
        }
    }

    private fun finishSoon() {
        lifecycleScope.launch { delay(1500); cleanupAndFinish() }
    }

    private fun cleanupAndFinish() {
        if (ended) return
        ended = true
        active = false
        timerJob?.cancel()
        timerJob = null
        CallService.stop(this)
        CallNotifications.clearIncoming(this)
        capturer?.stopCapture()
        capturer?.dispose()
        videoTrack?.dispose()
        videoSource?.dispose()
        audioTrack?.dispose()
        audioSource?.dispose()
        pc?.close()
        pc?.dispose()
        remoteView?.release()
        localView?.release()
        helper?.dispose()
        runCatching { eglBase.release() }
        factory?.dispose()
        finish()
    }

    override fun onBackPressed() {
        hangUp()
    }

    override fun onDestroy() {
        super.onDestroy()
        active = false
        if (!ended) {
            ended = true
            capturer?.stopCapture()
            caption_dispose()
            pc?.close(); pc?.dispose()
            remoteView?.release(); localView?.release()
            helper?.dispose()
            runCatching { eglBase.release() }
            factory?.dispose()
        }
    }

    private fun caption_dispose() {
        capturer?.dispose()
    }
}

private const val REQ_PERMS = 77

/** Minimal SdpObserver: logs failures, ignores routine callbacks. */
private open class SimpleSdpObserver : SdpObserver {
    override fun onCreateSuccess(desc: SessionDescription) {}
    override fun onSetSuccess() {}
    override fun onCreateFailure(error: String) = ActivityLog.d("call", "sdp create failure: $error")
    override fun onSetFailure(error: String) = ActivityLog.d("call", "sdp set failure: $error")
}
