/**
 * Marcbantu Africa — BantuTube frontend.
 * Video grid, shorts, watch page, upload, comments, likes, saves.
 */
(function () {
  'use strict';
  if (!window.Auth?.requireLogin()) return;
  if (!window.UI) { console.error('[bantutube] UI missing'); return; }

  const { $, $$, Fmt, Toast, Modal } = window.UI;

  const state = {
    tab: new URLSearchParams(location.search).get('tab') || 'foryou',
    category: '',
    search: '',
    videos: [],
    user: null,
    playingVideo: null,
    hls: null,
    currentShortIndex: 0,
    shorts: [],
  };

  // ============================================================
  // HELPERS
  // ============================================================
  const initials = (n) => Fmt.initials(n || '?');

  const fmtDuration = (s) => {
    if (!s || s < 1) return '0:00';
    const m = Math.floor(s / 60), r = Math.floor(s % 60);
    return `${m}:${String(r).padStart(2, '0')}`;
  };

  const fmtViews = (n) => {
    n = Number(n) || 0;
    if (n < 1000) return `${n} view${n === 1 ? '' : 's'}`;
    if (n < 1000000) return `${(n / 1000).toFixed(1)}K views`;
    return `${(n / 1000000).toFixed(1)}M views`;
  };

  const toast = (m, t = 'info') => {
    try { Toast[t] ? Toast[t](m) : Toast.show?.(m, t); } catch (e) { console.log('[bantutube]', m); }
  };

  // ============================================================
  // TABS
  // ============================================================
  function bindTabs() {
    $$('.bt-tab').forEach((el) => {
      el.addEventListener('click', () => {
        const t = el.dataset.tab;
        switchTab(t);
      });
    });
    $$('.bt-chip').forEach((el) => {
      el.addEventListener('click', () => {
        state.category = el.dataset.cat || '';
        $$('.bt-chip').forEach((c) => c.classList.toggle('active', c === el));
        load();
      });
    });
  }

  function switchTab(t) {
    state.tab = t;
    $$('.bt-tab').forEach((el) => el.classList.toggle('active', el.dataset.tab === t));
    const url = new URL(location.href);
    url.searchParams.set('tab', t);
    history.replaceState(null, '', url);

    $('#bt-categories').style.display = t === 'categories' ? 'flex' : 'none';

    if (t === 'shorts') {
      renderShortsInline();
    } else {
      load();
    }
  }

  // ============================================================
  // SEARCH
  // ============================================================
  function bindSearch() {
    const input = $('#bt-search');
    const clear = $('#bt-search-clear');
    if (!input) return;
    let debounce;
    input.addEventListener('input', () => {
      clear.style.display = input.value ? 'block' : 'none';
      clearTimeout(debounce);
      debounce = setTimeout(() => {
        state.search = input.value.trim().toLowerCase();
        if (state.tab === 'shorts') renderShortsInline();
        else load();
      }, 300);
    });
    clear?.addEventListener('click', () => {
      input.value = '';
      state.search = '';
      clear.style.display = 'none';
      if (state.tab === 'shorts') renderShortsInline();
      else load();
    });
  }

  // ============================================================
  // LOAD
  // ============================================================
  async function load() {
    const root = $('#bt-content');
    root.innerHTML = skeletons(6);

    try {
      let res;
      if (state.tab === 'saved') {
        res = await Api.videoList({ tab: 'saved' });
      } else if (state.tab === 'history') {
        res = await Api.videoList({ tab: 'history' });
      } else if (state.tab === 'continue') {
        res = await Api.videoContinueWatching();
      } else if (state.tab === 'mine') {
        res = await Api.videoList({ tab: 'mine' });
      } else if (state.tab === 'following') {
        res = await Api.videoList({ tab: 'following' });
      } else if (state.tab === 'categories') {
        res = await Api.videoList({ category: state.category });
      } else {
        res = await Api.videoList({ tab: 'foryou' });
      }

      let videos = res.ok ? (res.data || []) : [];

      if (state.search) {
        videos = videos.filter((v) =>
          (v.title || '').toLowerCase().includes(state.search) ||
          (v.description || '').toLowerCase().includes(state.search) ||
          (v.author_name || '').toLowerCase().includes(state.search)
        );
      }
      state.videos = videos;
      renderGrid(videos);
    } catch (e) {
      console.error(e);
      root.innerHTML = errorBlock('Failed to load videos. Try again.');
    }
  }

  function skeletons(n) {
    return `<div class="bt-grid">${Array(n).fill(0).map(() => `
      <div class="bt-skel">
        <div class="bt-skel-thumb"></div>
        <div class="bt-skel-body">
          <div class="bt-skel-line"></div>
          <div class="bt-skel-line short"></div>
        </div>
      </div>`).join('')}</div>`;
  }

  function errorBlock(msg) {
    return `<div class="bt-empty"><i class="fas fa-exclamation-triangle"></i><h3>Something went wrong</h3><p>${msg}</p>
      <button class="bt-btn bt-btn-primary" style="margin-top:1rem" onclick="location.reload()">Reload</button></div>`;
  }

  function emptyBlock(icon, title, sub) {
    return `<div class="bt-empty"><i class="fas ${icon}"></i><h3>${title}</h3><p>${sub}</p></div>`;
  }

  // ============================================================
  // GRID RENDERER
  // ============================================================
  function renderGrid(videos) {
    const root = $('#bt-content');
    if (!videos.length) {
      const empties = {
        foryou: ['fa-play-circle', 'No videos yet', 'Be the first to share a farming video. Tap "Upload" above.'],
        following: ['fa-user-check', 'Not following anyone yet', 'Follow farmers to see their videos here.'],
        categories: ['fa-th', 'No videos in this category', 'Try another category above.'],
        saved: ['fa-bookmark', 'No saved videos', 'Tap the bookmark on any video to save it for later.'],
        history: ['fa-history', 'Your watch history is empty', 'Videos you watch will show up here.'],
        continue: ['fa-play', 'Nothing to continue', 'Videos you started but didn\'t finish appear here.'],
        mine: ['fa-user', 'You haven\'t posted yet', 'Share a farming tip — tap "Upload".'],
      };
      const [i, t, s] = empties[state.tab] || empties.foryou;
      root.innerHTML = emptyBlock(i, t, s);
      return;
    }

    root.innerHTML = `<div class="bt-grid">${videos.map(card).join('')}</div>`;
    $$('.bt-card').forEach((el) => el.addEventListener('click', () => {
      openWatch(parseInt(el.dataset.id, 10));
    }));
  }

  function card(v) {
    const thumb = v.thumbnail_url
      ? `<img src="${v.thumbnail_url}" alt="" loading="lazy">`
      : `<i class="fas fa-play play"></i>`;
    const dur = v.duration_seconds ? `<span class="bt-card-dur">${fmtDuration(v.duration_seconds)}</span>` : '';
    const badge = v.content_type === 'short' ? `<span class="bt-card-badge">Short</span>` : '';
    return `
      <div class="bt-card" data-id="${v.id}">
        <div class="bt-card-thumb">${thumb}${badge}${dur}</div>
        <div class="bt-card-body">
          <div class="bt-card-title">${escapeHtml(v.title || '')}</div>
          <div class="bt-card-meta">
            <div class="bt-card-avatar">${initials(v.author_name)}</div>
            <span>${escapeHtml(v.author_name || 'Farmer')}</span>
          </div>
          <div class="bt-card-stats">
            <span><i class="fas fa-eye"></i> ${fmtViews(v.view_count)}</span>
            <span><i class="fas fa-heart"></i> ${v.like_count || 0}</span>
            <span><i class="fas fa-comment"></i> ${v.comment_count || 0}</span>
          </div>
        </div>
      </div>`;
  }

  // ============================================================
  // SHORTS (inline column view)
  // ============================================================
  async function renderShortsInline() {
    const root = $('#bt-content');
    root.innerHTML = skeletons(6);
    const res = await Api.videoList({ content_type: 'short' });
    let videos = res.ok ? (res.data || []) : [];
    if (state.search) {
      videos = videos.filter((v) =>
        (v.title || '').toLowerCase().includes(state.search) ||
        (v.author_name || '').toLowerCase().includes(state.search));
    }
    state.shorts = videos;
    if (!videos.length) {
      root.innerHTML = emptyBlock('fa-bolt', 'No shorts yet', 'Short videos (under 60s) show up here.');
      return;
    }
    root.innerHTML = `<div class="bt-shorts-grid">${videos.map((v) => `
      <div class="bt-short-card" data-id="${v.id}">
        ${v.thumbnail_url ? `<img src="${v.thumbnail_url}" alt="" loading="lazy">` : ''}
        <div class="bt-short-overlay">
          <div class="bt-short-title">${escapeHtml(v.title || '')}</div>
          <div class="bt-short-author">@${escapeHtml(v.author_name || 'Farmer')}</div>
        </div>
      </div>`).join('')}</div>`;
    $$('.bt-short-card').forEach((el) => el.addEventListener('click', () => {
      openShortsFullscreen(parseInt(el.dataset.id, 10));
    }));
  }

  // ============================================================
  // SHORTS FULLSCREEN
  // ============================================================
  function openShortsFullscreen(startId) {
    const fs = $('#bt-shorts-fs');
    const scroll = $('#bt-shorts-scroll');
    scroll.innerHTML = state.shorts.map((v) => shortSlide(v)).join('');
    fs.style.display = 'flex';
    document.body.style.overflow = 'hidden';

    // Attach videos
    $$('.bt-short-slide').forEach((slide) => {
      const v = slide.querySelector('video');
      const id = parseInt(slide.dataset.id, 10);
      const data = state.shorts.find((x) => x.id === id);
      if (data && data.hls_url) attachHls(v, data.hls_url);
      // tap to toggle
      slide.addEventListener('click', (e) => {
        if (e.target.closest('button')) return;
        if (v.paused) { v.play().catch(() => {}); slide.classList.remove('paused'); }
        else { v.pause(); slide.classList.add('paused'); }
      });
      // like
      slide.querySelector('[data-act="like"]')?.addEventListener('click', (e) => {
        e.stopPropagation();
        toggleLike(id, e.currentTarget);
      });
      slide.querySelector('[data-act="save"]')?.addEventListener('click', (e) => {
        e.stopPropagation();
        toggleSave(id, e.currentTarget);
      });
      slide.querySelector('[data-act="comment"]')?.addEventListener('click', (e) => {
        e.stopPropagation();
        openWatch(id);
      });
    });

    // Auto-play in view
    const io = new IntersectionObserver((entries) => {
      entries.forEach((e) => {
        const v = e.target.querySelector('video');
        if (!v) return;
        if (e.isIntersecting && e.intersectionRatio > 0.6) {
          v.play().catch(() => {});
          state.currentShortIndex = [...scroll.children].indexOf(e.target);
        } else {
          v.pause();
        }
      });
    }, { threshold: [0, 0.6, 1] });
    $$('.bt-short-slide').forEach((el) => io.observe(el));

    // Scroll to start video
    const startEl = scroll.querySelector(`.bt-short-slide[data-id="${startId}"]`);
    if (startEl) startEl.scrollIntoView({ block: 'start' });

    // Close
    $('#bt-shorts-close').onclick = () => {
      fs.style.display = 'none';
      document.body.style.overflow = '';
      $$('.bt-short-slide video').forEach((v) => v.pause());
      io.disconnect();
    };

    // ESC closes
    const onEsc = (e) => { if (e.key === 'Escape') { $('#bt-shorts-close').click(); document.removeEventListener('keydown', onEsc); } };
    document.addEventListener('keydown', onEsc);
  }

  function shortSlide(v) {
    return `
      <div class="bt-short-slide paused" data-id="${v.id}">
        <video playsinline preload="metadata" loop muted poster="${v.thumbnail_url || ''}"></video>
        <div class="bt-short-play-pause"><i class="fas fa-play"></i></div>
        <div class="bt-short-info">
          <h4>${escapeHtml(v.title || '')}</h4>
          <p>${escapeHtml(v.description || '')}</p>
        </div>
        <div class="bt-short-side">
          <button data-act="like"><i class="fas fa-heart"></i><small>${v.like_count || 0}</small></button>
          <button data-act="comment"><i class="fas fa-comment"></i><small>${v.comment_count || 0}</small></button>
          <button data-act="save"><i class="fas fa-bookmark"></i></button>
          <button data-act="share"><i class="fas fa-share"></i></button>
        </div>
      </div>`;
  }

  // ============================================================
  // WATCH MODAL
  // ============================================================
  async function openWatch(id) {
    const res = await Api.videoGet(id);
    if (!res.ok) { toast(res.error || 'Video not found', 'error'); return; }
    const v = res.data;
    state.playingVideo = v;

    const wrapper = $('#bt-watch');
    wrapper.style.display = 'flex';
    document.body.style.overflow = 'hidden';
    wrapper.innerHTML = `
      <div class="bt-watch-inner">
        <div class="bt-watch-header">
          <h3><i class="fas fa-play-circle" style="color:#d4a017"></i> Now playing</h3>
          <button class="bt-watch-close" id="bt-watch-close"><i class="fas fa-times"></i></button>
        </div>
        <div class="bt-watch-grid">
          <div class="bt-watch-main">
            <div class="bt-watch-player-wrap">
              <video id="bt-player" playsinline preload="metadata" poster="${v.thumbnail_url || ''}" controls></video>
            </div>
            <div class="bt-watch-meta">
              <h2 class="bt-watch-title">${escapeHtml(v.title || '')}</h2>
              <div class="bt-watch-sub">
                <span><i class="fas fa-eye"></i> ${fmtViews(v.view_count)}</span>
                <span><i class="fas fa-clock"></i> ${Fmt.dateRelative(v.published_at || v.created_at)}</span>
                ${v.duration_seconds ? `<span><i class="fas fa-hourglass-half"></i> ${fmtDuration(v.duration_seconds)}</span>` : ''}
              </div>
              <div class="bt-watch-author">
                <div class="avatar">${initials(v.author_name)}</div>
                <div class="who">
                  <b>${escapeHtml(v.author_name || 'Farmer')}</b>
                  <small>${escapeHtml(v.author_county || 'Kenya')}</small>
                </div>
                <button class="bt-btn bt-btn-ghost" id="bt-sub"><i class="fas fa-plus"></i> Follow</button>
              </div>
              <div class="bt-watch-actions">
                <button class="bt-action" id="bt-like"><i class="fas fa-heart"></i> <span>${v.like_count || 0}</span></button>
                <button class="bt-action" id="bt-save"><i class="fas fa-bookmark"></i> Save</button>
                <button class="bt-action" id="bt-share"><i class="fas fa-share"></i> Share</button>
                <button class="bt-action" id="bt-download"><i class="fas fa-download"></i> Download</button>
                <button class="bt-action" id="bt-report"><i class="fas fa-flag"></i> Report</button>
              </div>
              <div class="bt-watch-desc collapsed" id="bt-desc">${escapeHtml(v.description || 'No description.')}</div>
              <button class="bt-desc-toggle" id="bt-desc-toggle">Show more</button>

              <div class="bt-comments">
                <h4><i class="fas fa-comments"></i> Comments (<span id="bt-comment-count">${v.comment_count || 0}</span>)</h4>
                <div id="bt-comment-list"></div>
                <div class="bt-comment-input">
                  <input type="text" id="bt-comment-input" placeholder="Add a comment…">
                  <button class="bt-btn bt-btn-primary" id="bt-comment-send"><i class="fas fa-paper-plane"></i></button>
                </div>
              </div>
            </div>
          </div>
          <aside class="bt-watch-side">
            <h4>Related videos</h4>
            <div id="bt-related">Loading…</div>
          </aside>
        </div>
      </div>`;

    // Player
    const videoEl = document.getElementById('bt-player');
    if (v.hls_url) attachHls(videoEl, v.hls_url, v.id);
    else videoEl.src = v.stream_uid ? '' : '';

    // Close
    const close = () => {
      wrapper.style.display = 'none';
      document.body.style.overflow = '';
      if (state.hls) { try { state.hls.destroy(); } catch (e) {} state.hls = null; }
      videoEl.pause();
      document.removeEventListener('keydown', onEsc);
    };
    const onEsc = (e) => { if (e.key === 'Escape') close(); };
    document.addEventListener('keydown', onEsc);
    $('#bt-watch-close').onclick = close;

    // Actions
    $('#bt-like').onclick = (e) => toggleLike(v.id, e.currentTarget, v);
    $('#bt-save').onclick = (e) => toggleSave(v.id, e.currentTarget);
    $('#bt-share').onclick = () => copyShareLink(v.id);
    $('#bt-download').onclick = () => downloadVideo(v.id);
    $('#bt-report').onclick = () => openReport(v.id);
    $('#bt-sub').onclick = (e) => followAuthor(v.farmer_id, e.currentTarget);

    // Description expand
    const desc = $('#bt-desc');
    const toggle = $('#bt-desc-toggle');
    toggle.onclick = () => {
      const collapsed = desc.classList.toggle('collapsed');
      desc.classList.toggle('expanded', !collapsed);
      toggle.textContent = collapsed ? 'Show more' : 'Show less';
    };

    // Comments
    loadComments(v.id);
    $('#bt-comment-send').onclick = () => sendComment(v.id);

    // Load related
    loadRelated(v.id);
  }

  function attachHls(videoEl, url, videoId) {
    // Try native first (Safari)
    if (videoEl.canPlayType('application/vnd.apple.mpegurl')) {
      videoEl.src = url;
      bindProgress(videoEl, videoId);
      return;
    }
    if (window.Hls && window.Hls.isSupported()) {
      if (state.hls) { try { state.hls.destroy(); } catch (e) {} }
      const hls = new window.Hls({ enableWorker: true, lowLatencyMode: false });
      hls.loadSource(url);
      hls.attachMedia(videoEl);
      state.hls = hls;
      bindProgress(videoEl, videoId);
      return;
    }
    // Fallback — try direct
    videoEl.src = url;
  }

  function bindProgress(videoEl, videoId) {
    if (!videoId) return;
    let last = 0;
    videoEl.addEventListener('timeupdate', () => {
      const now = Date.now();
      if (now - last < 5000) return;
      last = now;
      const pos = Math.floor(videoEl.currentTime);
      if (pos < 2) return;
      Api.videoSaveProgress(videoId, { position_seconds: pos, duration_seconds: Math.floor(videoEl.duration || 0) }).catch(() => {});
    });
  }

  // ============================================================
  // COMMENTS
  // ============================================================
  async function loadComments(videoId) {
    const list = $('#bt-comment-list');
    list.innerHTML = '<div style="color:#8a9c8c; font-size:.85rem">Loading…</div>';
    const res = await Api.videoComments(videoId);
    if (!res.ok) { list.innerHTML = ''; return; }
    const items = res.data || [];
    if (!items.length) { list.innerHTML = '<div style="color:#8a9c8c; font-size:.85rem; padding:.4rem 0">No comments yet. Be the first.</div>'; return; }
    list.innerHTML = items.map((c) => `
      <div class="bt-comment">
        <div class="avatar">${initials(c.author_name)}</div>
        <div class="body">
          <div class="who">${escapeHtml(c.author_name || 'Farmer')}<span class="when">${Fmt.dateRelative(c.created_at)}</span></div>
          <div class="text">${escapeHtml(c.body || '')}</div>
        </div>
      </div>`).join('');
  }

  async function sendComment(videoId) {
    const input = $('#bt-comment-input');
    const body = (input.value || '').trim();
    if (!body) return;
    input.disabled = true;
    const res = await Api.videoComment(videoId, { body });
    input.disabled = false;
    if (!res.ok) { toast(res.error || 'Failed to comment', 'error'); return; }
    input.value = '';
    toast('Comment posted', 'success');
    loadComments(videoId);
    const cnt = $('#bt-comment-count');
    if (cnt) cnt.textContent = (parseInt(cnt.textContent, 10) || 0) + 1;
  }

  // ============================================================
  // RELATED
  // ============================================================
  async function loadRelated(videoId) {
    const box = $('#bt-related');
    const res = await Api.videoList({ tab: 'foryou', page_size: 8 });
    if (!res.ok) { box.textContent = '—'; return; }
    const list = (res.data || []).filter((v) => v.id !== videoId).slice(0, 6);
    if (!list.length) { box.innerHTML = '<div style="color:#8a9c8c;font-size:.85rem">Nothing else yet.</div>'; return; }
    box.innerHTML = list.map((v) => `
      <div class="bt-related" data-id="${v.id}">
        <div class="thumb">${v.thumbnail_url ? `<img src="${v.thumbnail_url}">` : ''}</div>
        <div class="info"><b>${escapeHtml(v.title || '')}</b><small>${escapeHtml(v.author_name || '')} · ${fmtViews(v.view_count)}</small></div>
      </div>`).join('');
    $$('.bt-related').forEach((el) => el.addEventListener('click', () => {
      $('#bt-watch-close').click();
      setTimeout(() => openWatch(parseInt(el.dataset.id, 10)), 100);
    }));
  }

  // ============================================================
  // ACTIONS
  // ============================================================
  async function toggleLike(id, btn, video) {
    const liked = btn.classList.toggle('active');
    const res = liked ? await Api.videoLike(id) : await Api.videoUnlike(id);
    if (!res.ok) {
      btn.classList.toggle('active', !liked);
      toast(res.error || 'Failed', 'error');
      return;
    }
    // Update count
    const cnt = btn.querySelector('span');
    if (cnt) cnt.textContent = Math.max(0, (parseInt(cnt.textContent, 10) || 0) + (liked ? 1 : -1));
  }

  async function toggleSave(id, btn) {
    const saved = btn.classList.toggle('active');
    const res = saved ? await Api.videoSave(id) : await Api.videoUnsave(id);
    if (!res.ok) { btn.classList.toggle('active', !saved); toast('Failed', 'error'); return; }
    toast(saved ? 'Saved to bookmarks' : 'Removed', 'success');
  }

  function copyShareLink(id) {
    const url = `${location.origin}/bantutube.html?watch=${id}`;
    navigator.clipboard?.writeText(url).then(() => toast('Link copied', 'success')).catch(() => toast(url, 'info'));
  }

  async function downloadVideo(id) {
    const res = await Api.videoDownloadUrl(id);
    if (!res.ok) { toast(res.error || 'Pro only', 'error'); return; }
    window.open(res.data.download_url, '_blank');
  }

  async function followAuthor(farmerId, btn) {
    const res = await Api.feedFollow(farmerId);
    if (!res.ok) { toast(res.error || 'Failed', 'error'); return; }
    btn.innerHTML = '<i class="fas fa-check"></i> Following';
    toast('Following', 'success');
  }

  function openReport(id) {
    const reasons = ['spam', 'nudity', 'violence', 'misinfo', 'other'];
    Modal.open(`
      <div style="padding:24px;">
        <h3 style="margin:0 0 12px;color:#1a3c2e">Report video</h3>
        <select id="bt-report-reason" style="width:100%;padding:10px;border-radius:10px;border:1.5px solid #e2e8dd;margin-bottom:12px">
          ${reasons.map((r) => `<option value="${r}">${r.charAt(0).toUpperCase() + r.slice(1)}</option>`).join('')}
        </select>
        <textarea id="bt-report-details" placeholder="Optional details" style="width:100%;padding:10px;border-radius:10px;border:1.5px solid #e2e8dd;min-height:80px"></textarea>
        <div style="display:flex;gap:12px;justify-content:flex-end;margin-top:16px">
          <button class="bt-action" onclick="this.closest('.modal-overlay').remove()">Cancel</button>
          <button class="bt-btn bt-btn-primary" id="bt-report-send">Send report</button>
        </div>
      </div>`);
    document.getElementById('bt-report-send').onclick = async () => {
      const reason = document.getElementById('bt-report-reason').value;
      const details = document.getElementById('bt-report-details').value;
      const res = await Api.videoReport(id, { reason, details });
      if (!res.ok) { toast(res.error || 'Failed', 'error'); return; }
      toast('Report submitted', 'success');
      document.querySelector('.modal-overlay')?.remove();
    };
  }

  // ============================================================
  // UPLOAD
  // ============================================================
  function openUpload() {
    const wrap = $('#bt-upload');
    wrap.style.display = 'flex';
    document.body.style.overflow = 'hidden';
    wrap.innerHTML = `
      <div class="bt-upload-inner">
        <h2><i class="fas fa-video"></i> Upload to BantuTube</h2>
        <div class="field">
          <label>Video file</label>
          <div class="dropzone" id="bt-drop">
            <i class="fas fa-cloud-upload-alt"></i>
            <p>Drag and drop or click to choose</p>
            <small>MP4, MOV, WebM — max 60 seconds for Shorts, up to 1 hour otherwise</small>
            <input type="file" id="bt-file" accept="video/*" style="display:none">
          </div>
          <div class="preview" id="bt-preview" style="display:none"><video controls></video></div>
        </div>
        <div class="field"><label>Title</label><input id="bt-title" maxlength="160" placeholder="e.g. How to plant maize correctly"></div>
        <div class="field"><label>Description</label><textarea id="bt-desc-input" maxlength="3000" placeholder="Describe your video..."></textarea></div>
        <div class="row2">
          <div class="field"><label>Category</label>
            <select id="bt-cat">
              <option value="maize">Maize</option><option value="dairy">Dairy</option>
              <option value="poultry">Poultry</option><option value="horticulture">Horticulture</option>
              <option value="weather">Weather</option><option value="finance">Finance</option>
              <option value="pest">Pest</option><option value="equipment">Equipment</option>
              <option value="other">Other</option>
            </select></div>
          <div class="field"><label>Type</label>
            <select id="bt-type">
              <option value="video">Full video</option>
              <option value="short">Short (&lt; 60s)</option>
            </select></div>
        </div>
        <div class="row2">
          <div class="field"><label>Visibility</label>
            <select id="bt-vis">
              <option value="public">Public</option>
              <option value="followers">Followers only</option>
              <option value="private">Private</option>
              <option value="pro_only">Pro only</option>
            </select></div>
          <div class="field"><label>Language</label>
            <select id="bt-lang">
              <option value="en">English</option><option value="sw">Kiswahili</option>
            </select></div>
        </div>
        <div class="progress" id="bt-progress" style="display:none"><div class="progress-fill" id="bt-progress-fill"></div></div>
        <div class="status" id="bt-status"></div>
        <div class="btns">
          <button class="bt-action" id="bt-upload-cancel">Cancel</button>
          <button class="bt-btn bt-btn-primary" id="bt-upload-go" disabled><i class="fas fa-upload"></i> Upload</button>
        </div>
      </div>`;

    const drop = $('#bt-drop'), file = $('#bt-file'), preview = $('#bt-preview').querySelector('video');
    let selectedFile = null;

    drop.addEventListener('click', () => file.click());
    drop.addEventListener('dragover', (e) => { e.preventDefault(); drop.classList.add('dragover'); });
    drop.addEventListener('dragleave', () => drop.classList.remove('dragover'));
    drop.addEventListener('drop', (e) => {
      e.preventDefault();
      drop.classList.remove('dragover');
      if (e.dataTransfer.files.length) { selectedFile = e.dataTransfer.files[0]; showPreview(); }
    });
    file.addEventListener('change', () => {
      if (file.files.length) { selectedFile = file.files[0]; showPreview(); }
    });

    function showPreview() {
      if (!selectedFile) return;
      preview.src = URL.createObjectURL(selectedFile);
      preview.load();
      preview.play().catch(() => {});
      $('#bt-preview').style.display = 'block';
      drop.querySelector('p').textContent = selectedFile.name;
      drop.querySelector('small').textContent = `${(selectedFile.size / 1024 / 1024).toFixed(1)} MB`;
      $('#bt-upload-go').disabled = false;
    }

    $('#bt-upload-cancel').onclick = closeUpload;
    $('#bt-upload-go').onclick = () => doUpload(selectedFile);
  }

  function closeUpload() {
    $('#bt-upload').style.display = 'none';
    document.body.style.overflow = '';
  }

  async function doUpload(file) {
    if (!file) return;
    const title = $('#bt-title').value.trim();
    if (!title) { toast('Title is required', 'warning'); return; }

    const go = $('#bt-upload-go');
    go.disabled = true;
    go.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Uploading...';
    const progress = $('#bt-progress');
    const fill = $('#bt-progress-fill');
    const status = $('#bt-status');
    progress.style.display = 'block';

    // 1. Get Stream direct upload URL
    const urlRes = await Api.videoUploadUrl();
    if (!urlRes.ok) {
      status.textContent = 'Failed: ' + (urlRes.error || 'could not get upload URL');
      go.disabled = false; go.innerHTML = '<i class="fas fa-upload"></i> Upload';
      return;
    }
    const { uploadURL, uid } = urlRes.data;

    // 2. Upload bytes to Stream (XHR for progress)
    status.textContent = 'Uploading video...';
    const uploadResult = await new Promise((resolve) => {
      const xhr = new XMLHttpRequest();
      xhr.open('POST', uploadURL);
      xhr.upload.onprogress = (e) => {
        if (e.lengthComputable) fill.style.width = `${Math.round((e.loaded / e.total) * 100)}%`;
      };
      xhr.onload = () => {
        if (xhr.status >= 200 && xhr.status < 300) resolve({ ok: true });
        else resolve({ ok: false, error: `HTTP ${xhr.status}` });
      };
      xhr.onerror = () => resolve({ ok: false, error: 'network' });
      // Stream's direct_upload endpoint requires multipart/form-data with a "file" field.
      // Sending the raw File body gets rejected with 400 because Stream doesn't know
      // which field holds the bytes.
      const fd = new FormData();
      fd.append('file', file);
      xhr.send(fd);
    });

    if (!uploadResult.ok) {
      status.textContent = 'Upload failed: ' + uploadResult.error;
      go.disabled = false; go.innerHTML = '<i class="fas fa-upload"></i> Upload';
      return;
    }

    // 3. Save metadata
    status.textContent = 'Saving metadata...';
    const metaRes = await Api.videoCreate({
      stream_uid: uid,
      title,
      description: $('#bt-desc-input').value,
      category: $('#bt-cat').value,
      content_type: $('#bt-type').value,
      visibility: $('#bt-vis').value,
      language: $('#bt-lang').value,
    });

    if (!metaRes.ok) {
      status.textContent = 'Failed: ' + (metaRes.error || 'metadata save failed');
      go.disabled = false; go.innerHTML = '<i class="fas fa-upload"></i> Upload';
      return;
    }

    status.textContent = 'Processing on Cloudflare Stream. This usually takes 30–60 seconds...';
    const videoId = metaRes.data.id;
    const interval = setInterval(async () => {
      const check = await Api.videoGet(videoId);
      if (check.ok && check.data.status === 'published') {
        clearInterval(interval);
        status.textContent = '✅ Published!';
        toast('Video published!', 'success');
        setTimeout(() => { closeUpload(); load(); }, 900);
      } else if (check.ok && check.data.status === 'pending') {
        clearInterval(interval);
        status.textContent = 'Awaiting moderation. We\'ll notify you when it\'s live.';
        setTimeout(closeUpload, 2500);
      }
    }, 4000);
  }

  // ============================================================
  // UTILITIES
  // ============================================================
  function escapeHtml(s) {
    if (!s) return '';
    return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  }

  // ============================================================
  // BOOT
  // ============================================================
  document.addEventListener('DOMContentLoaded', () => {
    bindTabs();
    bindSearch();
    $('#bt-upload-btn')?.addEventListener('click', openUpload);

    // Load current user
    Api.profile().then((r) => { if (r.ok) state.user = r.data; }).catch(() => {});

    // Initial tab
    if (state.tab === 'shorts') renderShortsInline();
    else {
      $$('.bt-tab').forEach((el) => el.classList.toggle('active', el.dataset.tab === state.tab));
      load();
    }

    // URL watch param — open a specific video
    const watchId = new URLSearchParams(location.search).get('watch');
    if (watchId) setTimeout(() => openWatch(parseInt(watchId, 10)), 600);
  });
})();
