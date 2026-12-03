/**
 * Marcbantu Africa — Voice Call client (WebRTC).
 */
(function () {
    'use strict';
    if (!window.Auth?.requireLogin()) return;

    const { $, $$, Fmt, Toast, Modal } = window.UI;

    // ============================================================
    // ON-PAGE DEBUG LOG (read logs on the phone without a PC)
    // ============================================================
    window.__btCallLog = [];
    function __btLog(msg) {
        try {
            const line = new Date().toISOString().slice(11, 19) + ' ' + msg;
            window.__btCallLog.push(line);
            console.log('[call]', msg);
            let panel = document.getElementById('__bt-call-log');
            if (!panel) {
                panel = document.createElement('div');
                panel.id = '__bt-call-log';
                panel.style.cssText = 'position:fixed;left:8px;right:8px;bottom:8px;max-height:35vh;overflow-y:auto;background:rgba(0,0,0,.82);color:#0f0;font-family:monospace;font-size:10px;padding:6px 8px;border-radius:8px;z-index:2147483647;pointer-events:auto;line-height:1.35;display:none';
                panel.innerHTML = '<div style="color:#ff0;font-weight:700;margin-bottom:4px">CALL LOG <button id="__bt-log-close" style="float:right;background:none;border:none;color:#ff0;cursor:pointer;font-size:12px">✕</button> <button id="__bt-log-copy" style="float:right;background:none;border:none;color:#0f0;cursor:pointer;font-size:10px;margin-right:6px">COPY</button></div><div id="__bt-log-body"></div>';
                document.body.appendChild(panel);
                panel.querySelector('#__bt-log-close').onclick = () => { panel.style.display = 'none'; };
                panel.querySelector('#__bt-log-copy').onclick = () => {
                    const txt = window.__btCallLog.join('\n');
                    navigator.clipboard?.writeText(txt).then(() => alert('Log copied — paste into chat')).catch(() => prompt('Copy this:', txt));
                };
            }
            panel.style.display = 'block';
            const body = panel.querySelector('#__bt-log-body');
            const div = document.createElement('div');
            div.textContent = line;
            body.appendChild(div);
            panel.scrollTop = panel.scrollHeight;
        } catch (e) {}
    }
    window.__btLog = __btLog;


    // ============================================================
    // RINGTONE (WebAudio, no asset needed)
    // ============================================================
    const __btRinger = {
        ctx: null, osc: null, gain: null, timer: null, audio: null,
        async play(kind) {
            this.stop();
            // Try mp3 asset first
            try {
                const src = kind === 'outgoing' ? '/assets/audio/ringback.mp3' : '/assets/audio/ring.mp3';
                const audio = new Audio(src);
                audio.loop = true;
                audio.volume = 0.85;
                await audio.play();
                this.audio = audio;
                return;
            } catch (e) {
                // fall through to synthesized
            }
            // Synthesized ring: short pulses of a two-tone beep
            try {
                if (!this.ctx) this.ctx = new (window.AudioContext || window.webkitAudioContext)();
                await this.ctx.resume();
                const ctx = this.ctx;
                const loop = () => {
                    const now = ctx.currentTime;
                    const makeBeep = (freq, start, dur) => {
                        const osc = ctx.createOscillator();
                        const g = ctx.createGain();
                        osc.frequency.value = freq;
                        osc.type = 'sine';
                        g.gain.setValueAtTime(0, now + start);
                        g.gain.linearRampToValueAtTime(0.25, now + start + 0.02);
                        g.gain.setValueAtTime(0.25, now + start + dur - 0.05);
                        g.gain.linearRampToValueAtTime(0, now + start + dur);
                        osc.connect(g); g.connect(ctx.destination);
                        osc.start(now + start); osc.stop(now + start + dur);
                    };
                    if (kind === 'outgoing') {
                        // ringback: long beep every 3s
                        makeBeep(440, 0, 1.2);
                        this.timer = setTimeout(loop, 3000);
                    } else {
                        // incoming: two short beeps, then pause
                        makeBeep(880, 0, 0.35);
                        makeBeep(660, 0.4, 0.35);
                        this.timer = setTimeout(loop, 1500);
                    }
                };
                loop();
            } catch (e) {
                console.warn('[call] ringtone unavailable', e);
            }
        },
        stop() {
            if (this.timer) { clearTimeout(this.timer); this.timer = null; }
            if (this.audio) { try { this.audio.pause(); this.audio.currentTime = 0; } catch (e) {} this.audio = null; }
            if (this.osc) { try { this.osc.stop(); } catch (e) {} this.osc = null; }
        }
    };


    // ICE servers are fetched per-call from the backend (Cloudflare Realtime TURN).
    // These are the fallback if the fetch fails.
    let ICE_SERVERS = [
        { urls: 'stun:stun.l.google.com:19302' },
        { urls: 'stun:stun1.l.google.com:19302' },
    ];

    async function refreshIceServers() {
        try {
            const r = await Api.callTurnCredentials();
            if (r.ok && r.data && Array.isArray(r.data.iceServers) && r.data.iceServers.length) {
                ICE_SERVERS = r.data.iceServers;
                __btLog('ice: loaded ' + ICE_SERVERS.length + ' server(s) from ' + (r.data.source || 'backend'));
                return true;
            } else {
                __btLog('ice: fetch failed, using fallback STUN (' + (r.error || 'no data') + ')');
            }
        } catch (e) {
            __btLog('ice: fetch threw ' + (e.message || e));
        }
        return false;
    }

    let call = {
        id: null,
        type: null,
        isCaller: false,
        peer: null,          // RTCPeerConnection
        localStream: null,
        remoteStream: null,
        pollTimer: null,
        icePollTimer: null,
        isActive: false,
        startedAt: null,
        otherUser: null,
        offeredSdp: null,
        answeredSdp: null,
        sentIceCount: 0,
        receivedIceCount: 0,
    };

    // ============================================================
    // UI HELPERS
    // ============================================================
    function showOverlay(html) {
        let el = document.getElementById('call-overlay');
        if (!el) {
            el = document.createElement('div');
            el.id = 'call-overlay';
            el.style.cssText = 'position:fixed;inset:0;background:rgba(26,60,46,0.92);z-index:99999;display:flex;align-items:center;justify-content:center;padding:20px;';
            document.body.appendChild(el);
        }
        el.innerHTML = html;
        el.style.display = 'flex';
    }

    function hideOverlay() {
        const el = document.getElementById('call-overlay');
        if (el) el.remove();
    }

    function initials(name) {
        if (!name) return '?';
        return name.split(' ').filter(Boolean).map(p => p[0]).slice(0, 2).join('').toUpperCase();
    }

    // ============================================================
    // RINGING (caller side)
    // ============================================================
    function showRingingUI(other) {
        showOverlay(`
            <div style="background:#fff;border-radius:20px;padding:2.5rem 2rem;max-width:400px;width:100%;text-align:center;">
                <div style="width:90px;height:90px;border-radius:50%;background:#1a3c2e;color:#e6b422;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:2rem;margin:0 auto 1rem;">${initials(other.full_name)}</div>
                <h2 style="margin:0 0 .3rem;color:#1a3c2e;">${other.full_name}</h2>
                <p style="margin:0;color:#4a5a4a;font-size:.9rem;">Calling...</p>
                <div style="margin-top:2rem;">
                    <button id="cancel-call" style="padding:14px 40px;border-radius:40px;background:#c0392b;color:#fff;border:none;font-weight:700;font-size:1rem;cursor:pointer;font-family:inherit;">
                        <i class="fas fa-phone-slash"></i> Cancel
                    </button>
                </div>
            </div>
        `);
        document.getElementById('cancel-call')?.addEventListener('click', () => { __btRinger.stop(); hangup('caller_cancel'); });
    }

    // ============================================================
    // INCOMING (callee side)
    // ============================================================
    function showIncomingUI(callData) {
        __btRinger.play('incoming');
        const typeText = callData.call_type === 'video' ? 'Incoming Video Call...' : 'Incoming call...';
        showOverlay(`
            <div style="background:#fff;border-radius:20px;padding:2.5rem 2rem;max-width:400px;width:100%;text-align:center;">
                <div style="width:90px;height:90px;border-radius:50%;background:#1a3c2e;color:#e6b422;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:2rem;margin:0 auto 1rem;animation:pulse 1.5s infinite;">${initials(callData.caller_name)}</div>
                <h2 style="margin:0 0 .3rem;color:#1a3c2e;">${callData.caller_name}</h2>
                <p style="margin:0;color:#4a5a4a;font-size:.9rem;">${typeText}</p>
                <div style="margin-top:2rem;display:flex;gap:1rem;justify-content:center;">
                    <button id="reject-call" style="padding:14px 30px;border-radius:40px;background:#c0392b;color:#fff;border:none;font-weight:700;cursor:pointer;font-family:inherit;">
                        <i class="fas fa-phone-slash"></i> Decline
                    </button>
                    <button id="accept-call" style="padding:14px 30px;border-radius:40px;background:#2e7d32;color:#fff;border:none;font-weight:700;cursor:pointer;font-family:inherit;">
                        <i class="fas fa-phone"></i> Answer
                    </button>
                </div>
            </div>
            <style>
                @keyframes pulse {
                    0%,100% { box-shadow: 0 0 0 0 rgba(212,160,23,0.7); }
                    50% { box-shadow: 0 0 0 20px rgba(212,160,23,0); }
                }
            </style>
        `);
        document.getElementById('reject-call')?.addEventListener('click', async () => {
            const result = await Api.callReject(callData.id);
            if (!result.ok) Toast.error(result.error || 'Could not decline the call');
            cleanup();
        });
        document.getElementById('accept-call')?.addEventListener('click', () => { __btRinger.stop(); answerIncoming(callData); });
    }

    // ============================================================
    // ACTIVE CALL
    // ============================================================
    function showActiveUI(other, connected) {
        const isVideo = call.type === 'video';
        const peerConnected = connected ||
            call.peer?.connectionState === 'connected' ||
            ['connected', 'completed'].includes(call.peer?.iceConnectionState);
        const videoHTML = isVideo ? `
            <div id="video-container" style="display:block; margin-bottom:1rem; position:relative; width:100%; aspect-ratio:4/3; background:#000; border-radius:12px; overflow:hidden;">
                <video id="remote-video" autoplay playsinline style="width:100%; height:100%; object-fit:cover;"></video>
                <video id="local-video" autoplay playsinline muted style="position:absolute; bottom:10px; right:10px; width:80px; height:60px; border-radius:8px; border:2px solid #fff; object-fit:cover;"></video>
            </div>
        ` : `
            <div style="width:90px;height:90px;border-radius:50%;background:#1a3c2e;color:#e6b422;display:flex;align-items:center;justify-content:center;font-weight:800;font-size:2rem;margin:0 auto 1rem;">${initials(other.full_name)}</div>
        `;

        showOverlay(`
            <div style="background:#fff;border-radius:20px;padding:2.5rem 2rem;max-width:400px;width:100%;text-align:center;">
                ${videoHTML}
                <h2 style="margin:0 0 .3rem;color:#1a3c2e;">${other.full_name}</h2>
                <p id="call-status" style="margin:0 0 .5rem;color:#2e7d32;font-weight:600;">${peerConnected ? 'Connected' : 'Connecting...'}</p>
                <p id="call-timer" style="margin:0;color:#4a5a4a;font-family:monospace;font-size:1.1rem;">00:00</p>
                <div style="margin-top:2rem;display:flex;gap:1rem;justify-content:center;flex-wrap:wrap;">
                    <button id="mute-btn" title="Mute mic" style="width:56px;height:56px;border-radius:50%;background:#e8f0e1;color:#1a3c2e;border:none;font-size:1.1rem;cursor:pointer;">
                        <i class="fas fa-microphone"></i>
                    </button>
                    ${isVideo ? `
                    <button id="video-btn" title="Toggle camera" style="width:56px;height:56px;border-radius:50%;background:#e8f0e1;color:#1a3c2e;border:none;font-size:1.1rem;cursor:pointer;">
                        <i class="fas fa-video"></i>
                    </button>
                    ` : ''}
                    <button id="speaker-btn" title="Toggle speaker" style="width:56px;height:56px;border-radius:50%;background:#e6b422;color:#1a3c2e;border:none;font-size:1.1rem;cursor:pointer;">
                        <i class="fas fa-volume-up"></i>
                    </button>
                    <button id="hangup-btn" style="padding:14px 40px;border-radius:40px;background:#c0392b;color:#fff;border:none;font-weight:700;cursor:pointer;font-family:inherit;font-size:1rem;">
                        <i class="fas fa-phone-slash"></i> End Call
                    </button>
                </div>
            </div>
        `);
        document.getElementById('hangup-btn')?.addEventListener('click', () => hangup('hangup'));
        document.getElementById('mute-btn')?.addEventListener('click', toggleMute);
        document.getElementById('speaker-btn')?.addEventListener('click', toggleSpeaker);
        if (isVideo) {
            document.getElementById('video-btn')?.addEventListener('click', toggleVideo);
        }
        __btEnsureAudioGraph();  // resume the audio context on this user gesture
        startTimer();
    }

    let timerInterval = null;
    function startTimer() {
        if (timerInterval) clearInterval(timerInterval);
        call.startedAt = Date.now();
        timerInterval = setInterval(() => {
            const el = document.getElementById('call-timer');
            if (!el) { clearInterval(timerInterval); return; }
            const secs = Math.floor((Date.now() - call.startedAt) / 1000);
            const m = Math.floor(secs / 60).toString().padStart(2, '0');
            const s = (secs % 60).toString().padStart(2, '0');
            el.textContent = `${m}:${s}`;
        }, 1000);
    }

    function toggleVideo() {
        if (!call.localStream) return;
        const tracks = call.localStream.getVideoTracks();
        if (tracks.length === 0) return;

        const track = tracks[0];
        track.enabled = !track.enabled;

        const btn = document.getElementById('video-btn');
        if (btn) {
            btn.innerHTML = track.enabled
                ? '<i class="fas fa-video"></i>'
                : '<i class="fas fa-video-slash"></i>';
            btn.style.background = track.enabled ? '#e8f0e1' : '#fde8e8';
            btn.style.color = track.enabled ? '#1a3c2e' : '#c0392b';
        }
    }

    function toggleMute() {
        const btn = document.getElementById('mute-btn');
        if (!call.localStream) return;
        const track = call.localStream.getAudioTracks()[0];
        if (!track) return;
        track.enabled = !track.enabled;
        btn.innerHTML = track.enabled
            ? '<i class="fas fa-microphone"></i>'
            : '<i class="fas fa-microphone-slash"></i>';
        btn.style.background = track.enabled ? '#e8f0e1' : '#fde8e8';
        btn.style.color = track.enabled ? '#1a3c2e' : '#c0392b';
    }

    // ============================================================
    // WEBRTC SETUP
    // ============================================================
    function createPeer() {
        __btLog('peer: creating RTCPeerConnection');
        const peer = new RTCPeerConnection({ iceServers: ICE_SERVERS });
        peer.onicecandidateerror = (e) => __btLog('peer: ICE candidate error url=' + (e.url || '') + ' code=' + (e.errorCode || ''));
        peer.onicegatheringstatechange = () => __btLog('peer: ICE gathering=' + peer.iceGatheringState);
        peer.onsignalingstatechange = () => {
            __btLog('peer: signaling=' + peer.signalingState);
            if (peer.signalingState === 'stable' && peer.iceConnectionState !== 'new') {
                try { __btRinger.stop(); } catch (e) {}
            }
        };

        peer.onicecandidate = (e) => {
            if (e.candidate) __btLog('peer: local ICE ' + (e.candidate.type || '?') + ' ' + (e.candidate.protocol || ''));
            if (e.candidate && call.id) {
                Api.callSetIce(call.id, e.candidate.toJSON()).then((r) => {
                    if (r.ok) call.sentIceCount++;
                });
            }
        };

        peer.ontrack = (e) => {
            __btLog('peer: remote track kind=' + (e.track?.kind || '?'));
            if (e.streams && e.streams[0]) {
                playRemoteStream(e.streams[0]);
            }
        };

        peer.oniceconnectionstatechange = () => {
            __btLog('peer: iceConnectionState=' + peer.iceConnectionState);
            if (peer.iceConnectionState === 'connected' || peer.iceConnectionState === 'completed') {
                try { __btRinger.stop(); } catch (e) {}
                const statusEl = document.getElementById('call-status');
                if (statusEl) statusEl.textContent = 'Connected';
            }
        };
        peer.onconnectionstatechange = () => {
            __btLog('peer: connection=' + peer.connectionState + ' ice=' + peer.iceConnectionState);
            if (peer.connectionState === 'connected') {
                try { __btRinger.stop(); } catch (e) {}
                const statusEl = document.getElementById('call-status');
                if (statusEl) statusEl.textContent = 'Connected';
            }
            if (peer.connectionState === 'failed' || peer.connectionState === 'disconnected') {
                hangup('connection_lost');
            }
        };

        return peer;
    }

    async function getUserMedia(type = 'voice') {
        if (call.localStream) return call.localStream;
        const stream = await navigator.mediaDevices.getUserMedia({
            audio: { echoCancellation: true, noiseSuppression: true, autoGainControl: true },
            video: type === 'video',
        });
        call.localStream = stream;
        return stream;
    }

    // ============================================================
    // Web Audio graph — routes remote audio directly to the speaker.
    // Bypasses the Android <audio> element routing bug entirely.
    // ============================================================
    let __btAudioCtx = null;
    let __btRemoteGain = null;
    let __btRemoteSource = null;
    let __btSpeakerOn = true;
    let __btMuted = false;

    async function __btEnsureAudioGraph() {
        if (!__btAudioCtx) {
            const Ctx = window.AudioContext || window.webkitAudioContext;
            __btAudioCtx = new Ctx();
            __btRemoteGain = __btAudioCtx.createGain();
            __btRemoteGain.gain.value = 1.0;
            __btRemoteGain.connect(__btAudioCtx.destination);
            __btLog('audio: Web Audio graph created, sampleRate=' + __btAudioCtx.sampleRate);
        }
        if (__btAudioCtx.state === 'suspended') {
            try {
                await __btAudioCtx.resume();
                __btLog('audio: ctx resumed (state=' + __btAudioCtx.state + ')');
            } catch (e) {
                __btLog('audio: ctx resume FAILED ' + (e.name || ''));
            }
        }
        return __btAudioCtx;
    }

    function __btApplyGain() {
        if (!__btRemoteGain) return;
        const target = __btMuted ? 0 : (__btSpeakerOn ? 1.0 : 0.05);
        __btRemoteGain.gain.value = target;
        __btLog('audio: gain=' + target + ' muted=' + __btMuted + ' speaker=' + __btSpeakerOn);
    }

    async function playRemoteStream(stream) {
        try { __btRinger.stop(); } catch (e) {}

        // 1. Handle Video
        if (call.type === 'video') {
            const remoteVid = document.getElementById('remote-video');
            if (remoteVid) {
                remoteVid.srcObject = stream;
                __btLog('audio: remote video stream attached');
            }
            const localVid = document.getElementById('local-video');
            if (localVid && call.localStream) {
                localVid.srcObject = call.localStream;
                __btLog('audio: local video stream attached');
            }
        }

        // 2. Handle Audio (Existing Android Fix)
        try {
            const ctx = await __btEnsureAudioGraph();
            if (__btRemoteSource) {
                try { __btRemoteSource.disconnect(); } catch (e) {}
                __btRemoteSource = null;
            }
            __btRemoteSource = ctx.createMediaStreamSource(stream);
            __btRemoteSource.connect(__btRemoteGain);
            __btApplyGain();
            __btLog('audio: remote stream connected to graph, tracks=' + stream.getAudioTracks().length);
        } catch (e) {
            __btLog('audio: WebAudio graph FAILED ' + (e.name || '') + ' ' + (e.message || ''));
            // Legacy fallback
            let audio = document.getElementById('remote-audio');
            if (!audio) {
                audio = document.createElement('audio');
                audio.id = 'remote-audio';
                audio.autoplay = true;
                audio.setAttribute('playsinline', '');
                document.body.appendChild(audio);
            }
            audio.srcObject = stream;
            audio.play().then(() => __btLog('audio: fallback <audio> playing'))
                            .catch((err) => __btLog('audio: fallback blocked ' + (err.name || '')));
        }
    }
    async function startCall(otherUserId, otherName, type = 'voice') {
        if (call.isActive) {
            Toast.warning('Already in a call');
            return;
        }
        call.isActive = true;
        call.isCaller = true;
        call.type = type;

        // Fetch fresh TURN credentials before anything else
        await refreshIceServers();

        try {
            await getUserMedia(type);
            __btLog('caller: mic OK, tracks=' + call.localStream.getAudioTracks().length);
        } catch (e) {
            __btLog('caller: mic FAILED ' + (e.name || '') + ' ' + (e.message || ''));
            Toast.error('Microphone access denied');
            cleanup();
            return;
        }

        const r = await Api.callInitiate({ callee_id: otherUserId, call_type: type });
        if (!r.ok) {
            Toast.error(r.error || 'Failed to call');
            cleanup();
            return;
        }

        call.id = r.data.call_id;
        call.otherUser = r.data.callee;

        showRingingUI(r.data.callee);
        __btLog('caller: call initiated id=' + r.data.call_id);
        __btRinger.play('outgoing');

        call.peer = createPeer();
        call.localStream.getTracks().forEach((t) => call.peer.addTrack(t, call.localStream));

        // Wait a moment for callee to accept, then create offer
        setTimeout(() => createAndSendOffer(), 500);

        startPollingCall();
        startPollingIncomingIce();
    }

    async function createAndSendOffer() {
        if (!call.peer) return;
        const offer = await call.peer.createOffer();
        await call.peer.setLocalDescription(offer);
        await Api.callSetOffer(call.id, { sdp: offer.sdp });
        __btLog('caller: sent offer (audio m-line=' + /m=audio/.test(offer.sdp) + ')');
    }

    // ============================================================
    // INCOMING CALL (answer flow)
    // ============================================================
    async function answerIncoming(callData) {
        if (call.isActive) return;
        call.isActive = true;

        // Fetch fresh TURN credentials for the callee side too
        await refreshIceServers();
        call.type = callData.call_type || 'voice';

        try {
            await getUserMedia(call.type);
            __btLog('callee: mic OK, tracks=' + call.localStream.getAudioTracks().length);
        } catch (e) {
            __btLog('callee: mic FAILED ' + (e.name || '') + ' ' + (e.message || ''));
            Toast.error('Microphone access denied');
            await Api.callReject(callData.id);
            cleanup();
            return;
        }

        call.id = callData.id;
        call.isCaller = false;
        call.otherUser = {
            id: callData.caller_id,
            full_name: callData.caller_name,
        };

        __btLog('callee: accepting call id=' + callData.id);
        const accepted = await Api.callAccept(callData.id);
        if (!accepted.ok) {
            Toast.error(accepted.error || 'Could not accept the call');
            cleanup();
            return;
        }

        call.peer = createPeer();
        call.localStream.getTracks().forEach((t) => call.peer.addTrack(t, call.localStream));

        showActiveUI(call.otherUser, false);
        __btLog('callee: active UI shown, polling for offer');

        // Wait for offer, then set it and create answer
        startPollingCall();
        startPollingIncomingIce();
    }

    // ============================================================
    // POLLING — call state
    // ============================================================
    function startPollingCall() {
        if (call.pollTimer) clearInterval(call.pollTimer);
        call.pollTimer = setInterval(pollCallState, 1200);
        pollCallState();
    }

    async function pollCallState() {
        if (!call.id) return;
        const r = await Api.callGet(call.id);
        if (!r.ok) return;
        const c = r.data;

        // Caller: check for answer
        if (call.isCaller && c.answer && c.status === 'accepted' && !call.answeredSdp) {
            call.answeredSdp = c.answer;
            showActiveUI(call.otherUser, false);
            await call.peer.setRemoteDescription({ type: 'answer', sdp: c.answer });
            console.log('[call] answer received');
        }

        // Caller: if rejected or missed, show UI and cleanup
        if (call.isCaller && ['rejected', 'missed', 'ended'].includes(c.status)) {
            Toast.info(c.status === 'rejected' ? 'Call declined' : 'Call ended');
            cleanup();
            return;
        }

        // Callee: check for offer
        if (!call.isCaller && c.offer && c.status === 'accepted' && !call.offeredSdp) {
            call.offeredSdp = c.offer;
            await call.peer.setRemoteDescription({ type: 'offer', sdp: c.offer });
            const answer = await call.peer.createAnswer();
            await call.peer.setLocalDescription(answer);
            await Api.callSetAnswer(call.id, { sdp: answer.sdp });
            __btLog('callee: sent answer (audio m-line=' + /m=audio/.test(answer.sdp) + ')');
            showActiveUI(call.otherUser, false);
        }

        // Both: check for ended/rejected from other side
        if (call.isActive && ['ended', 'rejected', 'missed', 'failed'].includes(c.status)) {
            Toast.info('Call ended');
            cleanup();
        }
    }

    // ============================================================
    // POLLING — incoming ICE candidates
    // ============================================================
    function startPollingIncomingIce() {
        if (call.icePollTimer) clearInterval(call.icePollTimer);
        call.icePollTimer = setInterval(pollIncomingIce, 1500);
    }

    async function pollIncomingIce() {
        if (!call.id || !call.peer) return;
        const r = await Api.callGet(call.id);
        if (!r.ok) return;
        const c = r.data;

        // Get ICE candidates from the OTHER side
        const field = call.isCaller ? 'callee_candidates' : 'caller_candidates';
        const raw = c[field];
        if (!raw) return;

        let arr = [];
        try { arr = JSON.parse(raw); } catch (e) { return; }

        // Add any we haven't processed yet
        for (let i = call.receivedIceCount; i < arr.length; i++) {
            try {
                await call.peer.addIceCandidate(new RTCIceCandidate(arr[i]));
                call.receivedIceCount++;
            } catch (e) {
                console.warn('[call] ice add failed', e);
            }
        }
    }

    // ============================================================
    // HANGUP / CLEANUP
    // ============================================================
    async function hangup(reason) {
        if (!call.id) { cleanup(); return; }
        try {
            await Api.callEnd(call.id);
        } catch (e) {}
        cleanup();
    }

    function cleanup() {
        // Remove the autoplay unlock button if present
        try { document.getElementById('__bt-audio-unlock')?.remove(); } catch (e) {}
        try { __btRinger.stop(); } catch (e) {}
        if (call.pollTimer) clearInterval(call.pollTimer);
        if (call.icePollTimer) clearInterval(call.icePollTimer);
        if (timerInterval) clearInterval(timerInterval);

        if (call.peer) {
            try { call.peer.close(); } catch (e) {}
        }
        if (call.localStream) {
            call.localStream.getTracks().forEach((t) => t.stop());
        }

        const audio = document.getElementById('remote-audio');
        if (audio) { audio.srcObject = null; audio.remove(); }

        call = {
            id: null, isCaller: false, peer: null, localStream: null,
            remoteStream: null, pollTimer: null, icePollTimer: null,
            isActive: false, startedAt: null, otherUser: null,
            offeredSdp: null, answeredSdp: null,
            sentIceCount: 0, receivedIceCount: 0,
        };

        hideOverlay();
    }

    // ============================================================
    // BACKGROUND POLLING — incoming calls
    // ============================================================
    function startIncomingPoll() {
        setInterval(async () => {
            if (call.isActive) return;
            if (document.hidden) return;
            const r = await Api.callIncoming();
            if (!r.ok) return;
            const incoming = r.data?.call;
            if (incoming && incoming.id !== call.id) {
                // Fresh incoming call — show UI
                call.id = incoming.id;
                call.isCaller = false;
                call.isActive = false;
                call.otherUser = {
                    id: incoming.caller_id,
                    full_name: incoming.caller_name,
                };
                showIncomingUI(incoming);
            } else if (!incoming && call.id && !call.isCaller && !call.isActive && !call.peer) {
                cleanup();
            }
        }, 2000);
    }

    // ============================================================
    // EXPORTS
    // ============================================================
    window.Call = {
        start: startCall,
        hangup: hangup,
    };

    // ============================================================
    // BOOT — start listening for incoming calls
    // ============================================================
    document.addEventListener('DOMContentLoaded', () => {
        // Only start polling if user is on a page where calls make sense
        if (Auth.isLoggedIn()) {
            startIncomingPoll();
        }
    });
})();
