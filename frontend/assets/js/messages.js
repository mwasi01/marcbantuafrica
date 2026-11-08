/**
 * Marcbantu Africa — Direct Messages.
 * Mobile-optimized: caching, optimistic UI, adaptive polling.
 */
(function () {
    'use strict';
    if (!window.Auth?.requireLogin()) return;

    if (!window.UI) {
        console.error('[messages.js] window.UI missing — app.js failed to load.');
        return;
    }

    const { $, $$, Fmt, Toast, Modal } = window.UI;

    // Version banner — so both users can confirm they're on the latest build
    const BT_VERSION = '2026-10-11-v3';
    window.BT_VERSION = BT_VERSION;
    window.addEventListener('load', () => {
        const el = document.createElement('div');
        el.id = 'bt-version';
        el.style.cssText = 'position:fixed;bottom:2px;right:6px;font-size:9px;color:#8a9c8c;background:rgba(255,255,255,.85);padding:2px 6px;border-radius:6px;z-index:9998;pointer-events:none;font-family:monospace';
        el.textContent = BT_VERSION;
        document.body.appendChild(el);
        console.log('[messages] version', BT_VERSION);
    });


    // ============================================================
    // CALL BUTTONS — delegated, permanent
    // ============================================================
    (function __btCallDelegation() {
        document.addEventListener('click', (e) => {
            // Voice call
            const callBtn = e.target.closest && e.target.closest('#call-btn');
            if (callBtn) {
                e.preventDefault();
                e.stopPropagation();
                const c = window.__btCurrentConvo
                       || (window.state && window.state.currentConvo);
                if (!c || !c.other_user) {
                    console.warn('[call] no current conversation');
                    if (window.Toast) Toast.error('No conversation selected');
                    return;
                }
                if (!window.Call || typeof window.Call.start !== 'function') {
                    console.warn('[call] window.Call.start missing');
                    if (window.Toast) Toast.error('Calling not available');
                    return;
                }
                console.log('[call] initiating voice call to', c.other_user.id, c.other_user.full_name);
                window.Call.start(c.other_user.id, c.other_user.full_name, 'voice');
                return;
            }

            // Video call
            const videoBtn = e.target.closest && e.target.closest('#video-call-btn');
            if (videoBtn) {
                e.preventDefault();
                e.stopPropagation();
                const c = window.__btCurrentConvo
                       || (window.state && window.state.currentConvo);
                if (!c || !c.other_user) {
                    console.warn('[call] no current conversation');
                    if (window.Toast) Toast.error('No conversation selected');
                    return;
                }
                if (!window.Call || typeof window.Call.start !== 'function') {
                    console.warn('[call] window.Call.start missing');
                    if (window.Toast) Toast.error('Calling not available');
                    return;
                }
                console.log('[call] initiating video call to', c.other_user.id, c.other_user.full_name);
                window.Call.start(c.other_user.id, c.other_user.full_name, 'video');
                return;
            }

            // Back button (in case it also broke)
            const backBtn = e.target.closest && e.target.closest('#chat-back-btn');
            if (backBtn) {
                e.preventDefault();
                e.stopPropagation();
                try {
                    document.getElementById('messages-layout')?.classList.remove('showing-chat');
                    window.__btCurrentConvo = null;
                    if (window.state) state.currentConvo = null;
                    if (typeof renderConversations === 'function') renderConversations();
                    if (typeof renderEmptyChat === 'function') renderEmptyChat();
                } catch (err) { console.warn('[call] back failed', err); }
                return;
            }
        }, true);  // capture phase — survives stopPropagation elsewhere
        console.log('[messages] call-button delegation installed');
    })();


    // ============================================================
    // UTILITIES & OVERLAYS
    // ============================================================
    function cacheGet(key) {
        try {
            const data = localStorage.getItem('bt_msg_cache_' + key);
            return data ? JSON.parse(data) : null;
        } catch (e) { return null; }
    }

    function cacheSet(key, data) {
        try {
            localStorage.setItem('bt_msg_cache_' + key, JSON.stringify(data));
        } catch (e) { console.warn('[cache] set failed', e); }
    }

    function linkify(text) {
        if (!text) return '';
        const urlRegex = /(https?:\/\/[^\s]+)/g;
        return text.replace(urlRegex, (url) => {
            return `<a href="${url}" class="in-app-link" data-url="${url}" style="color:#2e7d32;text-decoration:underline;cursor:pointer">${url}</a>`;
        });
    }

    function openInAppBrowser(url) {
        const overlay = document.createElement('div');
        overlay.id = 'in-app-browser';
        overlay.style.cssText = 'position:fixed;inset:0;z-index:100000;background:#fff;display:flex;flex-direction:column;font-family:inherit';
        overlay.innerHTML = `
            <div style="display:flex;align-items:center;padding:10px;background:#f5f5f5;border-bottom:1px solid #ddd">
                <button id="browser-close" style="border:none;background:none;cursor:pointer;font-size:1.2rem;margin-right:10px">✕</button>
                <div id="browser-url-bar" style="flex:1;background:#fff;padding:5px 10px;border-radius:20px;font-size:0.8rem;color:#666;border:1px solid #ccc;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${url}</div>
            </div>
            <div id="browser-loader" style="position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);color:#8a9c8c"><i class="fas fa-spinner fa-spin" style="font-size:2rem"></i></div>
            <iframe id="browser-frame" src="${url}" style="flex:1;border:none;width:100%;height:100%"></iframe>
        `;
        document.body.appendChild(overlay);
        const frame = overlay.querySelector('#browser-frame');
        const loader = overlay.querySelector('#browser-loader');
        frame.onload = () => { if (loader) loader.style.display = 'none'; };
        overlay.querySelector('#browser-close').onclick = () => overlay.remove();
    }

    function openViewOnceOverlay(msgId, attachment) {
        const { url, kind } = attachment;
        const overlay = document.createElement('div');
        overlay.style.cssText = 'position:fixed;inset:0;background:rgba(0,0,0,.95);z-index:99999;display:flex;align-items:center;justify-content:center;padding:20px';

        let content = '';
        if (kind === 'image') content = `<img src="${url}" style="max-width:100%;max-height:100%;border-radius:12px">`;
        else if (kind === 'video') content = `<video controls autoplay playsinline style="max-width:100%;max-height:100%;border-radius:12px" src="${url}"></video>`;
        else if (kind === 'audio') content = `
            <div style="text-align:center;color:#fff">
                <i class="fas fa-headphones" style="font-size:4rem;margin-bottom:20px;display:block"></i>
                <audio controls autoplay src="${url}"></audio>
            </div>`;

        overlay.innerHTML = `${content}<div style="position:absolute;top:20px;right:20px;color:#fff;font-size:1.4rem;cursor:pointer" id="vo-close">✕</div>`;
        document.body.appendChild(overlay);

        const close = () => {
            overlay.remove();
            loadMessages(false);
        };
        overlay.querySelector('#vo-close').onclick = close;
        setTimeout(close, 10000); // 10s auto-close
    }

    function openDocPreview(url, mime) {
        if (mime && (mime.includes('pdf') || mime.includes('html') || mime.includes('text'))) {
            openInAppBrowser(url);
        } else {
            Toast.info('Preview not available for this file type. Downloading instead...');
            window.open(url, '_blank');
        }
    }


    // ---------- Direct-to-R2 uploader (no size cap) ----------
    async function __btUploadDirect(file, context) {
        const MAX_UPLOAD = 500 * 1024 * 1024; // 500 MB
        if (file.size > MAX_UPLOAD) {
            const mb = (file.size / 1024 / 1024).toFixed(1);
            return { ok: false, error: `File is ${mb}MB. Max upload size is 500MB.` };
        }
        // 1. Ask backend for a presigned PUT URL
        const presign = await Api.dmUploadPresign({
            filename: file.name,
            mime: file.type || 'application/octet-stream',
            size: file.size,
            context,
        });
        if (!presign.ok) {
            // Fall back to the legacy multipart endpoint if presign fails
            console.warn('[upload] presign failed, falling back to multipart', presign.error);
            return await Api.dmUpload(file, { context });
        }
        const { upload_url, file_key } = presign.data;

        // 2. PUT directly to R2
        const put = await fetch(upload_url, {
            method: 'PUT',
            body: file,
            headers: { 'Content-Type': file.type || 'application/octet-stream' },
        });
        if (!put.ok) {
            return { ok: false, error: 'R2 PUT failed: ' + put.status };
        }

        // 3. Tell backend to record metadata
        const done = await Api.dmUploadComplete({
            file_key,
            file_name: file.name,
            file_size: file.size,
            mime_type: file.type,
            context,
        });
        return done;
    }

    // ---------- Config ----------
    const PAGE_SIZE = 30;               // smaller payload
    const POLL_DESKTOP = 5000;          // 5s
    const POLL_MOBILE = 30000;          // 15s — battery + network friendly
    const MESSAGES_TTL = 60_000;        // cache messages 60s

    const isMobile = /Android|iPhone|iPad|iPod|Mobile|Opera Mini/i.test(navigator.userAgent);

    // ---------- State with local cache ----------
    let state = {
        conversations: [],
        currentConvo: null,
        messages: [],
        pollTimer: null,
        isFetching: false,
        lastMessagesHash: '',
        me: null,
        cache: {
            conversations: null,
            conversationsAt: 0,
            messages: {},           // { [convoId]: { data, at } }
        },
    };

    // ============================================================
    // INIT
    // ============================================================
    async function loadMe() {
        // Use cached user if available
        const cached = Auth.getUser();
        if (cached) state.me = cached;

        const r = await Api.profile();
        if (r.ok) {
            state.me = r.data;
            Auth.setUser(state.me);
        }
    }

    // ============================================================
    // CONVERSATIONS
    // ============================================================
    async function loadConversations(force = false) {
        const age = Date.now() - state.cache.conversationsAt;
        const fresh = state.cache.conversations && age < MESSAGES_TTL;

        // Render cached instantly
        if (fresh && !force) {
            state.conversations = state.cache.conversations;
            renderConversations();
            updateBadge();
            return;
        }

        // Show stale cache first
        if (state.cache.conversations) {
            state.conversations = state.cache.conversations;
            renderConversations();
        }

        const r = await Api.dmConversations();
        if (!r.ok) {
            // If we have no cache, show error; else silently ignore
            if (!state.cache.conversations) {
                $('#conv-items').innerHTML = '<div style="padding:30px;text-align:center;color:#c0392b;font-size:.85rem">Failed to load</div>';
            }
            return;
        }

        state.conversations = r.data || [];
        state.cache.conversations = state.conversations;
        state.cache.conversationsAt = Date.now();
        renderConversations();
        updateBadge();
    }

    function renderConversations() {
        const container = $('#conv-items');
        if (!container) return;

        if (!state.conversations.length) {
            container.innerHTML =
                '<div style="padding:40px 20px;text-align:center;color:#8a9c8c;font-size:.85rem">' +
                    '<i class="fas fa-comment-dots" style="font-size:2rem;opacity:.4;margin-bottom:.5rem;display:block"></i>' +
                    'No conversations yet.<br>Start one with "New Message".' +
                '</div>';
            return;
        }

        const search = ($('#conv-search')?.value || '').toLowerCase();
        const filtered = search
            ? state.conversations.filter((c) =>
                (c.other_user?.full_name || '').toLowerCase().includes(search))
            : state.conversations;

        container.innerHTML = filtered.map((c) => {
            const u = c.other_user || {};
            const initials = Fmt.initials(u.full_name || 'F');
            const last = c.last_message || {};
            const preview = last.body || 'No messages yet';
            const isActive = state.currentConvo && state.currentConvo.id === c.id;

            return (
                '<div class="conv-item ' + (isActive ? 'active' : '') + '" data-convo-id="' + c.id + '">' +
                    '<div class="conv-avatar">' + initials + '</div>' +
                    '<div class="conv-body">' +
                        '<div class="conv-name">' +
                            '<span>' + escapeHtml(u.full_name || 'Farmer') + '</span>' +
                            '<span class="conv-time">' + (c.last_message_at ? Fmt.dateRelative(c.last_message_at) : '') + '</span>' +
                        '</div>' +
                        '<div class="conv-preview">' +
                            (last.sender_id === state.me?.id ? '<strong>You:</strong> ' : '') +
                            escapeHtml(Fmt.truncate(preview, 45)) +
                            (c.unread_count > 0 ? '<span class="conv-badge">' + c.unread_count + '</span>' : '') +
                        '</div>' +
                    '</div>' +
                '</div>'
            );
        }).join('');

        $$('.conv-item').forEach((el) => {
            el.addEventListener('click', () => openConversation(parseInt(el.dataset.convoId)));
        });
    }

    // ============================================================
    // OPEN CONVERSATION — instant from cache
    // ============================================================
    async function openConversation(convoId) {
        if (state.currentConvo && state.currentConvo.id === convoId) return;

        let convo = state.conversations.find((c) => c.id === convoId);

        // No cached meta — fetch quickly
        if (!convo) {
            const r = await Api.dmGetConversation(convoId);
            if (!r.ok) { Toast.error('Conversation not found'); return; }
            convo = r.data;
        }

        state.currentConvo = convo;
        window.__btCurrentConvo = convo;
        renderConversations();
        renderChatHeader();

        // Render messages from cache IMMEDIATELY if we have them
        const cached = state.cache.messages[convoId];
        if (cached) {
            state.messages = cached.data;
            renderMessages();
        } else {
            // Show a light loader
            const box = $('#chat-messages');
            if (box) box.innerHTML = '<div style="text-align:center;padding:20px;color:#8a9c8c;font-size:.85rem"><i class="fas fa-spinner fa-spin"></i></div>';
        }

        $('#messages-layout').classList.add('showing-chat');

        // Now fetch fresh in background
        await loadMessages(false);

        restartPolling();
    }

    function renderChatHeader() {
        const c = state.currentConvo;
        if (!c) return;
        const u = c.other_user || {};
        const initials = Fmt.initials(u.full_name || 'F');

        $('#chat-area').innerHTML =
            '<div class="chat-header">' +
                '<button class="chat-back" id="chat-back-btn"><i class="fas fa-arrow-left"></i></button>' +
                '<div class="chat-header-avatar">' + initials + '</div>' +
                '<div style="flex:1;min-width:0">' +
                    '<div class="chat-header-name">' + escapeHtml(u.full_name || 'Farmer') + '</div>' +
                    '<div class="chat-header-loc">' + escapeHtml([u.county, u.location].filter(Boolean).join(', ') || 'Kenya') + '</div>' +
                '</div>' +
                '<button id="call-btn" class="chat-header-icon" title="Voice call"><i class="fas fa-phone"></i></button>' +
                '<button id="video-call-btn" class="chat-header-icon" title="Video call"><i class="fas fa-video"></i></button>' +
            '</div>' +
            '<div class="chat-messages" id="chat-messages"></div>' +
            '<div class="chat-compose" id="chat-compose">' +
                '<div class="compose-input-wrap">' +
                    '<button id="attach-toggle" class="compose-icon" title="Attach"><i class="fas fa-plus"></i></button>' +
                    '<textarea id="msg-input" rows="1" placeholder="Message"></textarea>' +
                    '<button id="emoji-btn" class="compose-icon" title="Emoji"><i class="far fa-smile"></i></button>' +
                    '<button id="camera-inline" class="compose-icon" title="Camera"><i class="fas fa-camera"></i></button>' +
                '</div>' +
                '<button id="mic-btn" class="compose-main" title="Record voice note"><i class="fas fa-microphone"></i></button>' +
                '<button id="send-btn" class="compose-main send-btn" title="Send" style="display:none"><i class="fas fa-paper-plane"></i></button>' +
            '</div>' +
            '<div id="attach-sheet" class="attach-sheet" style="display:none">' +
              '<button class="attach-item" id="att-doc"><i class="fas fa-file" style="background:#7f66ff;color:#fff"></i><span>Document</span></button>' +
              '<button class="attach-item" id="att-cam"><i class="fas fa-camera" style="background:#ff2e74;color:#fff"></i><span>Camera</span></button>' +
              '<button class="attach-item" id="att-gallery"><i class="fas fa-image" style="background:#a857ff;color:#fff"></i><span>Gallery</span></button>' +
              '<button class="attach-item" id="att-audio"><i class="fas fa-headphones" style="background:#f39c12;color:#fff"></i><span>Audio</span></button>' +
              '<button class="attach-item" id="att-video"><i class="fas fa-video" style="background:#ff2e74;color:#fff"></i><span>Video</span></button>' +
            '</div>' +
            '<div id="attach-preview" class="attach-preview" style="display:none"></div>' +
            '<div id="recording-bar" class="recording-bar" style="display:none">' +
                '<button id="rec-cancel" class="rec-icon"><i class="fas fa-trash"></i></button>' +
                '<span class="rec-dot"></span>' +
                '<span id="rec-time">0:00</span>' +
                '<span class="rec-hint">Recording…</span>' +
                '<button id="rec-send" class="rec-icon rec-send"><i class="fas fa-paper-plane"></i></button>' +
            '</div>' +
            '<input type="file" id="img-input" accept="image/*" style="display:none">' +
            '<input type="file" id="cam-input" accept="image/*" capture="environment" style="display:none">' +
            '<input type="file" id="file-input" style="display:none">' +
            '<input type="file" id="video-input" accept="video/*" style="display:none">' +
            '<input type="file" id="audio-input" accept="audio/*" style="display:none">';

        const _oldInput = $('#msg-input');
        const sendBtn = $('#send-btn');

        _oldInput.addEventListener('input', () => {
            sendBtn.disabled = !input.value.trim();
            _oldInput.style.height = 'auto';
            _oldInput.style.height = Math.min(_oldInput.scrollHeight, 120) + 'px';
        });

        _oldInput.addEventListener('keydown', (e) => {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                sendMessage();
            }
        });

        sendBtn.addEventListener('click', sendMessage);

                // -------- WHATSAPP-STYLE COMPOSER (with emoji + camera) --------
        const $el = (id) => document.getElementById(id);
        const composerInput   = $el('msg-input');
        const composerSendBtn = $el('send-btn');
        const composerMicBtn  = $el('mic-btn');
        const composerAttachToggle = $el('attach-toggle');
        const composerAttachSheet  = $el('attach-sheet');
        const composerAttachPreview = $el('attach-preview');
        const composerRecBar  = $el('recording-bar');
        const composerRecTime = $el('rec-time');
        const composerEmojiBtn = $el('emoji-btn');
        const composerCamInline = $el('camera-inline');

        window.__btAttachState = { file: null, kind: null, previewUrl: null, viewOnce: false };
        let recorder = null;
        let recChunks = [];
        let recTimer = null;
        let recStart = 0;

        function refreshMainButton() {
            const hasContent = (composerInput?.value || '').trim().length > 0 || window.__btAttachState.file;
            if (hasContent) {
                composerMicBtn.style.display = 'none';
                composerSendBtn.style.display = 'inline-flex';
            } else {
                composerMicBtn.style.display = 'inline-flex';
                composerSendBtn.style.display = 'none';
            }
        }

        if (composerInput) {
            composerInput.addEventListener('input', () => {
                composerInput.style.height = 'auto';
                composerInput.style.height = Math.min(composerInput.scrollHeight, 120) + 'px';
                refreshMainButton();
            });
            composerInput.addEventListener('keydown', (e) => {
                if (e.key === 'Enter' && !e.shiftKey) {
                    e.preventDefault();
                    if (window.__btAttachState.file || composerInput.value.trim()) sendMessage();
                }
            });
        }

        if (composerSendBtn) {
            composerSendBtn.addEventListener('click', (e) => { e.preventDefault(); sendMessage(); });
        }

        if (composerAttachToggle) {
            composerAttachToggle.addEventListener('click', (e) => {
                e.stopPropagation();
                const open = composerAttachSheet.style.display === 'flex';
                composerAttachSheet.style.display = open ? 'none' : 'flex';
            });
        }
        document.addEventListener('click', (e) => {
            if (composerAttachSheet && composerAttachSheet.style.display === 'flex'
                && !composerAttachSheet.contains(e.target) && e.target !== composerAttachToggle) {
                composerAttachSheet.style.display = 'none';
            }
        });

        window.__btClearAttachment = function() {
            const st = window.__btAttachState;
            if (st.previewUrl) URL.revokeObjectURL(st.previewUrl);
            window.__btAttachState = { file: null, kind: null, previewUrl: null, viewOnce: false };
            if (composerAttachPreview) {
                composerAttachPreview.style.display = 'none';
                composerAttachPreview.innerHTML = '';
            }
            refreshMainButton();
        };

        function showAttachmentPreview() {
            const st = window.__btAttachState;
            if (!st.file || !composerAttachPreview) return;
            const f = st.file;
            const sizeKb = (f.size / 1024).toFixed(0);
            const kindIcon = st.kind === 'image' ? 'fa-image' :
                             st.kind === 'video' ? 'fa-video' :
                             st.kind === 'audio' ? 'fa-headphones' : 'fa-file';
            const viewOnceUI = st.kind === 'image'
                ? '<button class="chip-vo' + (st.viewOnce ? ' on' : '') + '" id="vo-toggle" title="View once"><i class="fas fa-fire"></i></button>'
                : '';
            const thumb = st.kind === 'image' && st.previewUrl
                ? '<img src="' + st.previewUrl + '">'
                : '<i class="fas ' + kindIcon + '"></i>';
            composerAttachPreview.innerHTML =
                '<div class="attach-chip-new">' + thumb +
                  '<div class="chip-info"><span>' + f.name + '</span><small>' + sizeKb + ' KB</small></div>' +
                  viewOnceUI +
                  '<button class="chip-x-new" data-x>&times;</button>' +
                '</div>';
            composerAttachPreview.style.display = 'block';
            composerAttachPreview.querySelector('[data-x]')?.addEventListener('click', () => window.__btClearAttachment());
            composerAttachPreview.querySelector('#vo-toggle')?.addEventListener('click', (e) => {
                window.__btAttachState.viewOnce = !window.__btAttachState.viewOnce;
                e.currentTarget.classList.toggle('on', window.__btAttachState.viewOnce);
            });
            refreshMainButton();
        }

        // Attach sheet items
        $el('att-cam')?.addEventListener('click', () => { composerAttachSheet.style.display='none'; $el('cam-input').click(); });
        $el('att-gallery')?.addEventListener('click', () => { composerAttachSheet.style.display='none'; $el('img-input').click(); });
        $el('att-doc')?.addEventListener('click', () => { composerAttachSheet.style.display='none'; $el('file-input').click(); });
        $el('att-video')?.addEventListener('click', () => { composerAttachSheet.style.display='none'; $el('video-input').click(); });
        $el('att-audio')?.addEventListener('click', () => { composerAttachSheet.style.display='none'; $el('audio-input').click(); });

        // Inline camera button
        if (composerCamInline) {
            composerCamInline.addEventListener('click', () => $el('cam-input').click());
        }

        // File inputs
        const _setAttach = (f, kind, withPreview) => {
            window.__btAttachState = { file: f, kind, previewUrl: withPreview ? URL.createObjectURL(f) : null, viewOnce: false };
            showAttachmentPreview();
        };
        $el('cam-input')?.addEventListener('change', (e) => { const f=e.target.files[0]; if (!f) return; _setAttach(f, 'image', true); e.target.value=''; });
        $el('img-input')?.addEventListener('change', (e) => { const f=e.target.files[0]; if (!f) return; _setAttach(f, 'image', true); e.target.value=''; });
        $el('file-input')?.addEventListener('change', (e) => { const f=e.target.files[0]; if (!f) return; _setAttach(f, 'file', false); e.target.value=''; });
        $el('video-input')?.addEventListener('change', (e) => { const f=e.target.files[0]; if (!f) return; _setAttach(f, 'video', true); e.target.value=''; });
        $el('audio-input')?.addEventListener('change', (e) => { const f=e.target.files[0]; if (!f) return; _setAttach(f, 'audio', false); e.target.value=''; });

        // -------- EMOJI PICKER (proper) --------
        const EMOJI_DATA = {
            '😀 Smileys': ['😀','😃','😄','😁','😆','😅','😂','🤣','😊','😇','🙂','🙃','😉','😌','😍','🥰','😘','😗','😙','😚','😋','😛','😝','😜','🤪','🤨','🧐','🤓','😎','🥳','😏','😒','😞','😔','😟','😕','🙁','😣','😖','😫','😩','🥺','😢','😭','😤','😠','😡','🤬','🤯','😳','🥵','🥶','😱','😨','😰','😥','😓','🤗','🤔','🤭','🤫','🤥','😶','😐','😑','😬','🙄','😯','😦','😧','😮','😲','🥱','😴','🤤','😪','😵','🤐','🥴','🤢','🤮','🤧','😷'],
            '👍 Gestures': ['👍','👎','👌','✌️','🤞','🤟','🤘','👏','🙌','👐','🤲','🤝','🙏','✋','🤚','🖐️','🖖','👋','💪','🦾','✊','👊','🤛','🤜','☝️','👇','👆','👈','👉','🖕','🖐️'],
            '❤️ Hearts': ['❤️','🧡','💛','💚','💙','💜','🖤','🤍','🤎','💔','❣️','💕','💞','💓','💗','💖','💘','💝','💟','♥️','💋'],
            '🌾 Farm': ['🌾','🌱','🌿','🍀','🌳','🌴','🌵','🌷','🌹','🌺','🌻','🌸','💐','🍄','🌰','🥜','🐄','🐖','🐑','🐐','🐓','🦃','🐔','🐣','🐤','🐥','🐝','🦋','🐛','🐜','🐞','🐌','🐢','🐍','🦎'],
            '🍅 Food': ['🍅','🥕','🌽','🌶️','🥔','🍠','🧅','🧄','🥦','🥬','🥒','🍆','🥑','🍌','🍎','🍐','🍊','🍋','🍉','🍇','🍓','🫐','🍒','🍑','🥭','🍍','🥥','🥝','🍞','🧀','🥚','🍳','🥛','☕','🍵','🥤'],
            '🌦️ Weather': ['☀️','🌤️','⛅','🌥️','☁️','🌦️','🌧️','⛈️','🌩️','🌨️','❄️','☃️','⛄','🌬️','💨','🌪️','🌈','☔','💧','🌊','🔥','⭐','🌟','✨','⚡','🌙','🌛','🌜','🌚','🌕','🌖'],
            '💰 Money': ['💰','💵','💴','💶','💷','💸','💳','🧾','💎','⚖️','🔑','🔒','📈','📉','📊','💹'],
            '✅ Symbols': ['✅','❌','✔️','☑️','❗','❓','❕','❔','‼️','⁉️','⚠️','🚫','♻️','🆗','🆕','🆒','🆓','🔴','🟠','🟡','🟢','🔵','🟣','⚫','⚪','🟤','🔺','🔻','🔸','🔹'],
        };

        function buildEmojiPicker() {
            const existing = document.getElementById('bt-emoji-picker');
            if (existing) existing.remove();

            const picker = document.createElement('div');
            picker.id = 'bt-emoji-picker';
            picker.style.cssText = 'position:absolute;bottom:64px;left:12px;right:12px;max-width:420px;background:#fff;border:1px solid #e2e8dd;border-radius:16px;box-shadow:0 12px 32px rgba(0,0,0,.15);z-index:9999;overflow:hidden;display:flex;flex-direction:column';

            // Category tabs
            const tabs = document.createElement('div');
            tabs.style.cssText = 'display:flex;overflow-x:auto;border-bottom:1px solid #eef1ea;background:#fbfcf9';
            Object.keys(EMOJI_DATA).forEach((cat, idx) => {
                const t = document.createElement('button');
                t.textContent = cat;
                t.style.cssText = 'flex-shrink:0;background:none;border:none;padding:10px 14px;font-family:inherit;font-size:.8rem;font-weight:600;color:' + (idx === 0 ? '#1a3c2e' : '#8a9c8c') + ';cursor:pointer;border-bottom:2px solid ' + (idx === 0 ? '#e6b422' : 'transparent');
                t.dataset.cat = cat;
                t.onclick = () => {
                    tabs.querySelectorAll('button').forEach((b) => { b.style.color = '#8a9c8c'; b.style.borderBottom = '2px solid transparent'; });
                    t.style.color = '#1a3c2e'; t.style.borderBottom = '2px solid #e6b422';
                    renderGrid(cat);
                };
                tabs.appendChild(t);
            });
            picker.appendChild(tabs);

            // Grid area
            const grid = document.createElement('div');
            grid.style.cssText = 'display:grid;grid-template-columns:repeat(8,1fr);gap:2px;padding:8px;max-height:280px;overflow-y:auto';
            picker.appendChild(grid);

            function renderGrid(cat) {
                grid.innerHTML = '';
                (EMOJI_DATA[cat] || []).forEach((em) => {
                    const b = document.createElement('button');
                    b.type = 'button';
                    b.textContent = em;
                    b.style.cssText = 'background:none;border:none;font-size:1.4rem;padding:6px 0;cursor:pointer;border-radius:6px;line-height:1';
                    b.onmouseenter = () => b.style.background = '#e8f0e1';
                    b.onmouseleave = () => b.style.background = 'none';
                    b.onclick = (ev) => {
                        ev.stopPropagation();
                        composerInput.value += em;
                        composerInput.focus();
                        refreshMainButton();
                    };
                    grid.appendChild(b);
                });
            }
            renderGrid(Object.keys(EMOJI_DATA)[0]);

            document.querySelector('.chat-compose').style.position = 'relative';
            document.querySelector('.chat-compose').appendChild(picker);

            // Close on outside click — attach AFTER current event loop
            setTimeout(() => {
                const closer = (ev) => {
                    if (!picker.contains(ev.target) && ev.target !== composerEmojiBtn) {
                        picker.remove();
                        document.removeEventListener('click', closer);
                    }
                };
                document.addEventListener('click', closer);
            }, 0);

            return picker;
        }

        if (composerEmojiBtn) {
            composerEmojiBtn.addEventListener('click', (e) => {
                e.stopPropagation();
                const open = document.getElementById('bt-emoji-picker');
                if (open) open.remove();
                else buildEmojiPicker();
            });
        }

        // Voice recording
        if (composerMicBtn) {
            composerMicBtn.addEventListener('click', async () => {
                if (recorder) return;
                try {
                    const stream = await navigator.mediaDevices.getUserMedia({ audio: true });
                    recorder = new MediaRecorder(stream);
                    recChunks = [];
                    recorder.ondataavailable = (e) => { if (e.data.size) recChunks.push(e.data); };
                    recorder.onstop = () => {
                        stream.getTracks().forEach(t => t.stop());
                        const blob = new Blob(recChunks, { type: recorder.mimeType || 'audio/webm' });
                        recorder = null;
                        composerRecBar.style.display = 'none';
                        clearInterval(recTimer);
                        if (!blob.size) return;
                        const ext = blob.type.includes('mp4') ? 'm4a' : 'webm';
                        const file = new File([blob], 'voice-' + Date.now() + '.' + ext, { type: blob.type });
                        _setAttach(file, 'audio', true);
                    };
                    recorder.start();
                    recStart = Date.now();
                    composerRecBar.style.display = 'flex';
                    recTimer = setInterval(() => {
                        const s = Math.floor((Date.now() - recStart) / 1000);
                        composerRecTime.textContent = Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0');
                    }, 500);
                } catch (e) { Toast.error('Microphone denied: ' + (e.message || e.name)); }
            });
        }
        $el('rec-cancel')?.addEventListener('click', () => {
            if (recorder) { recorder.onstop = null; recorder.stop(); }
            clearInterval(recTimer);
            if (composerRecBar) composerRecBar.style.display = 'none';
        });
        $el('rec-send')?.addEventListener('click', () => {
            if (recorder) recorder.stop();
            clearInterval(recTimer);
        });

        refreshMainButton();

    }

    function renderEmptyChat() {
        $('#chat-area').innerHTML =
            '<div class="empty-chat">' +
                '<i class="fas fa-comments"></i>' +
                '<h3 style="color:#1a3c2e;margin:0 0 .3rem">No conversation selected</h3>' +
                '<p style="margin:0">Pick a conversation or start a new one.</p>' +
            '</div>';
    }

    // ============================================================
    // LOAD MESSAGES — smaller page + cache
    // ============================================================
    async function loadMessages(preserveScroll) {
        if (!state.currentConvo) return;
        if (state.isFetching) return;         // prevent poll stacking
        state.isFetching = true;
        try {
        const convoId = state.currentConvo.id;
        const container = $('#chat-messages');

        if (!preserveScroll && !container) { state.isFetching = false; return; }

        // === INSTANT: render from local cache first (0ms) ===
        const cached = cacheGet(convoId);
        if (cached && cached.length && !preserveScroll) {
            state.messages = cached;
            renderMessages(false);
        }

        const r = await Api.dmMessages(convoId, { page: 1, page_size: PAGE_SIZE });
        if (!r.ok) {
            if (!preserveScroll && container) {
                container.innerHTML = '<div style="text-align:center;padding:20px;color:#c0392b">Failed to load messages</div>';
            }
            return;
        }

        state.messages = r.data || [];
        state.cache.messages[convoId] = { data: state.messages, at: Date.now() };
        cacheSet(convoId, state.messages);
        renderMessages(preserveScroll);

        if (state.currentConvo.unread_count > 0) {
            await Api.dmMarkRead(convoId);
            state.currentConvo.unread_count = 0;
            loadConversations(true);   // force refresh inbox
        }
        } finally {
            state.isFetching = false;
        }
    }

    function renderMessages(preserveScroll) {
        const container = $('#chat-messages');
        if (!container) return;

        // Skip redraw if nothing changed
        const hash = JSON.stringify(state.messages.map(m => [m.id, m.body, m.read_at, m.attachment ? 1 : 0]));
        if (hash === state.lastMessagesHash && !preserveScroll) {
            return;
        }
        state.lastMessagesHash = hash;

        const prevScrollHeight = container.scrollHeight;
        const wasAtBottom = container.scrollTop + container.clientHeight >= prevScrollHeight - 50;

        if (!state.messages.length) {
            container.innerHTML = '<div style="text-align:center;padding:40px;color:#8a9c8c;font-size:.85rem">No messages yet. Say hi! 👋</div>';
            return;
        }

        container.innerHTML = state.messages.map((m) => {
            const mine = m.sender_id === state.me?.id;
            let readMark = '';
            if (mine) {
                if (m._pending) readMark = '<span style="opacity:.5">⏳</span>';
                else if (m._failed) readMark = '<span style="color:#c0392b">!</span>';
                else if (m.read_at) readMark = '<span class="read">✓✓</span>';
                else readMark = '<span>✓</span>';
            }
            const a = m.attachment;
            const uploadOverlay = m._uploading
                ? '<div class="msg-upload-spinner"><i class="fas fa-spinner fa-spin"></i></div>'
                : '';
            let attachmentHtml = '';
            if (a && a.url) {
                if (a.view_once) {
                    const viewed = (function() {
                        try { return localStorage.getItem('viewed_' + m.id) === '1'; } catch(e) { return false; }
                    })();
                    if (viewed) {
                        attachmentHtml = '<div class="msg-attach view-once-viewed"><i class="fas fa-fire"></i> Opened</div>';
                    } else {
                        attachmentHtml = `<div class="msg-attach ${a.kind === 'image' ? 'image' : ''} view-once" data-once-id="${m.id}" data-once-url="${a.url}" data-once-kind="${a.kind}">
                            <i class="fas fa-fire"></i><span>Tap to view once</span></div>`;
                    }
                } else if (a.kind === 'audio') {
                    attachmentHtml = '<div class="msg-attach audio"><div class="voice-note-player"><audio controls preload="metadata" src="' + a.url + '"></audio></div></div>';
                } else if (a.kind === 'video') {
                    attachmentHtml = '<div class="msg-attach video"><video controls preload="metadata" src="' + a.url + '"></video></div>';
                } else if (a.kind === 'image') {
                    attachmentHtml = '<div class="msg-attach image"><img src="' + a.url + '" alt="" loading="lazy" data-view-image></div>';
                } else {
                    attachmentHtml = `<div class="msg-attach file">
                        <button class="btn-preview" data-preview-url="${a.url}" data-mime="${a.mime || ''}" style="background:none;border:none;cursor:pointer;color:#1a3c2e;font-weight:600;display:flex;align-items:center;gap:5px">
                            <i class="fas fa-file"></i><span>${escapeHtml(a.name || 'file')}</span>
                        </button>
                        <a href="${a.url}" download style="margin-left:10px;font-size:0.7rem;color:#8a9c8c;text-decoration:none">Download</a>
                    </div>`;
                }
            }
            attachmentHtml = attachmentHtml.replace('<div class="msg-attach', uploadOverlay + '<div class="msg-attach');
            return (
                '<div class="msg ' + (mine ? 'mine' : 'theirs') + '">' +
                    (m.body ? '<div class="msg-bubble">' + linkify(m.body) + '</div>' : '') +
                    attachmentHtml +
                    '<div class="msg-meta">' + Fmt.time(m.created_at) + ' ' + readMark + '</div>' +
                '</div>'
            );
        }).join('');

        // Wire image lightbox
        container.querySelectorAll('[data-view-image]').forEach((img) => {
            img.style.cursor = 'pointer';
            img.addEventListener('click', () => window.open(img.src, '_blank'));
        });

        // Wire view-once
        container.querySelectorAll('.view-once').forEach((el) => {
            el.style.cursor = 'pointer';
            el.addEventListener('click', () => {
                const id = el.dataset.onceId;
                const url = el.dataset.onceUrl;
                const kind = el.dataset.onceKind;
                try { localStorage.setItem('viewed_' + id, '1'); } catch(e) {}
                openViewOnceOverlay(id, { url, kind });
            });
        });

        // Wire in-app links
        container.querySelectorAll('.in-app-link').forEach((link) => {
            link.addEventListener('click', (e) => {
                e.preventDefault();
                openInAppBrowser(link.dataset.url);
            });
        });

        // Wire document previews
        container.querySelectorAll('.btn-preview').forEach((btn) => {
            btn.addEventListener('click', () => {
                openDocPreview(btn.dataset.previewUrl, btn.dataset.mime);
            });
        });

        if (!preserveScroll || wasAtBottom) {
            container.scrollTop = container.scrollHeight;
        } else if (preserveScroll) {
            const diff = container.scrollHeight - prevScrollHeight;
            if (diff > 0) container.scrollTop += diff;
        }
    }

    // ============================================================
    // SEND MESSAGE — optimistic
    // ============================================================
    async function sendMessage() {
        if (!state.currentConvo) return;
        const inputEl = document.getElementById('msg-input');
        let body = inputEl.value.trim();
        const att = window.__btAttachState || { file: null, kind: null, viewOnce: false };

        if (!body && !att.file) return;

        // Upload attachment first
        let attachment = null;
        const tempId0 = 'temp-up-' + Date.now();

        if (att.file) {
            // Optimistic insert with spinner BEFORE upload finishes
            const upMsg = {
                id: tempId0,
                sender_id: state.me?.id,
                body,
                created_at: new Date().toISOString(),
                read_at: null,
                attachment: { kind: att.kind, url: att.previewUrl, name: att.file.name, size: att.file.size, mime: att.file.type, view_once: !!att.viewOnce },
                _uploading: true,
                _pending: true,
            };
            state.messages.push(upMsg);
            renderMessages();

            const up = await __btUploadDirect(att.file, 'dm');
            if (!up.ok) {
                state.messages = state.messages.filter(m => m.id !== tempId0);
                renderMessages();
                Toast.error('Upload failed: ' + (up.error || 'unknown'));
                return;
            }
            const d = up.data || {};
            const url = d.url || d.file_url || (d.file_key ? ('https://api.marcbantuafrica.com/files/' + d.file_key) : null);
            attachment = {
                kind: att.kind,
                url,
                file_key: d.file_key,
                name: att.file.name,
                size: att.file.size,
                mime: att.file.type,
                view_once: !!att.viewOnce,
            };
            try { window.__btClearAttachment(); } catch (e) {}
        }

        inputEl.value = '';
        inputEl.style.height = 'auto';
        document.getElementById('send-btn').style.display = 'none';
        document.getElementById('mic-btn').style.display = 'inline-flex';

        // If attachment was uploaded, replace the placeholder id
        const tempId = att.file ? tempId0 : ('temp-' + Date.now());
        if (!att.file) {
            const tempMsg = {
                id: tempId,
                sender_id: state.me?.id,
                body,
                created_at: new Date().toISOString(),
                read_at: null,
                attachment: null,
                _pending: true,
            };
            state.messages.push(tempMsg);
            renderMessages();
        } else {
            // Replace placeholder message body with the real one
            const idx0 = state.messages.findIndex(m => m.id === tempId0);
            if (idx0 !== -1) {
                state.messages[idx0].body = body;
                state.messages[idx0]._uploading = false;
                state.messages[idx0].attachment = attachment;
            }
            renderMessages();
        }

        const r = await Api.dmSend(state.currentConvo.id, { body, attachment });
        const idx = state.messages.findIndex((m) => m.id === tempId);
        if (idx !== -1) {
            if (r.ok) {
                state.messages[idx] = r.data;
            } else {
                state.messages[idx]._pending = false;
                state.messages[idx]._failed = true;
                Toast.error(r.error || 'Failed to send');
            }
        }
        state.cache.messages[state.currentConvo.id] = { data: state.messages, at: Date.now() };
        cacheSet(state.currentConvo.id, state.messages);
        renderMessages();
        loadConversations(true);
    }

    // ============================================================
    // POLLING — slower on mobile, silent
    // ============================================================
    function restartPolling() {
        if (state.pollTimer) clearInterval(state.pollTimer);

        const interval = isMobile ? POLL_MOBILE : POLL_DESKTOP;

        state.pollTimer = setInterval(async () => {
            if (document.hidden) return;

            if (state.currentConvo) {
                await loadMessages(true);
            }
            await loadConversations(true);
        }, interval);
    }

    async function updateBadge() {
        const r = await Api.dmUnreadCount();
        if (!r.ok) return;
        const count = r.data?.unread_count || 0;
        const badge = $('#msg-badge');
        if (badge) {
            badge.textContent = count > 99 ? '99+' : count;
            badge.style.display = count > 0 ? 'inline-block' : 'none';
        }
        // Also update sidebar badge if present
        $$('#msg-badge-sidebar').forEach((b) => {
            b.textContent = count > 99 ? '99+' : count;
            b.style.display = count > 0 ? 'inline-block' : 'none';
        });
    }

    // ============================================================
    // NEW MESSAGE MODAL
    // ============================================================
    async function openNewChatModal() {
        const r = await Api.dmSearchFarmers({});
        const farmers = r.ok ? r.data : [];

        const modal = Modal.open(
            '<div style="padding:28px;max-width:480px">' +
                '<h2 style="margin:0 0 6px;color:#1a3c2e"><i class="fas fa-comment-dots" style="color:#d4a017"></i> New Message</h2>' +
                '<p style="margin:0 0 16px;color:#4a5a4a;font-size:.9rem">Choose a farmer to message.</p>' +
                '<input type="text" id="farmer-search" placeholder="Search farmers by name..." style="width:100%;padding:12px 16px;border-radius:12px;border:1.5px solid #e2e8dd;font-family:inherit;font-size:.95rem;margin-bottom:14px">' +
                '<div id="farmer-list" style="max-height:320px;overflow-y:auto;display:flex;flex-direction:column;gap:4px">' +
                    renderFarmerOptions(farmers) +
                '</div>' +
                '<div style="display:flex;gap:12px;justify-content:flex-end;margin-top:16px">' +
                    '<button type="button" class="btn-outline" data-action="cancel">Cancel</button>' +
                '</div>' +
            '</div>'
        );

        const searchInput = modal.querySelector('#farmer-search');
        const listEl = modal.querySelector('#farmer-list');

        searchInput.addEventListener('input', async () => {
            const q = searchInput.value.trim();
            const resp = await Api.dmSearchFarmers({ q });
            listEl.innerHTML = renderFarmerOptions(resp.ok ? resp.data : []);
            bindFarmerOptions();
        });

        function bindFarmerOptions() {
            listEl.querySelectorAll('[data-pick-farmer]').forEach((el) => {
                el.addEventListener('click', async () => {
                    const fid = parseInt(el.dataset.pickFarmer);
                    const start = await Api.dmStartConversation(fid);
                    Modal.close(modal);
                    if (!start.ok) { Toast.error(start.error); return; }
                    await loadConversations(true);
                    const convo = state.conversations.find((c) => c.id === start.data.id);
                    if (convo) {
                        openConversation(start.data.id);
                    } else {
                        state.currentConvo = start.data;
                        renderChatHeader();
                        await loadMessages();
                        $('#messages-layout').classList.add('showing-chat');
                    }
                });
            });
        }

        bindFarmerOptions();
        modal.querySelector('[data-action="cancel"]').addEventListener('click', () => Modal.close(modal));
    }

    function renderFarmerOptions(farmers) {
        if (!farmers.length) {
            return '<div style="text-align:center;padding:30px;color:#8a9c8c;font-size:.85rem">No farmers found</div>';
        }
        return farmers.map((f) => {
            const initials = Fmt.initials(f.full_name);
            return (
                '<div data-pick-farmer="' + f.id + '" style="padding:12px;border-radius:10px;cursor:pointer;display:flex;gap:12px;align-items:center">' +
                    '<div style="width:40px;height:40px;border-radius:50%;background:#1a3c2e;color:#e6b422;display:flex;align-items:center;justify-content:center;font-weight:700;font-size:.85rem;flex-shrink:0">' + initials + '</div>' +
                    '<div style="flex:1;min-width:0">' +
                        '<div style="font-weight:600;color:#1a3c2e;font-size:.92rem">' + escapeHtml(f.full_name) + '</div>' +
                        '<div style="font-size:.78rem;color:#8a9c8c">' + escapeHtml([f.county, f.location].filter(Boolean).join(', ') || 'Kenya') + '</div>' +
                    '</div>' +
                '</div>'
            );
        }).join('');
    }

    function escapeHtml(s) {
        if (!s) return '';
        return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
    }

    // ============================================================
    // BOOT
    // ============================================================
    document.addEventListener('DOMContentLoaded', async () => {
        await loadMe();
        await loadConversations();
        await updateBadge();
        restartPolling();

        $('#conv-search')?.addEventListener('input', renderConversations);
        $('#new-chat-btn')?.addEventListener('click', openNewChatModal);

        const urlParams = new URLSearchParams(window.location.search);
        const cid = urlParams.get('c');
        if (cid) openConversation(parseInt(cid));
    });
})();
