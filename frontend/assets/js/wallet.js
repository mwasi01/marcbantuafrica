/**
 * Marcbantu Africa — Marcbantu Coin wallet (web).
 *
 * Internal credits: send, earn, top-up (mock rail), ledger and leaderboard.
 * All amounts are whole coins — the API rejects fractional values.
 */
(function () {
    'use strict';
    if (!window.Auth?.requireLogin()) return;

    if (!window.UI) {
        console.error('[wallet.js] window.UI missing — app.js failed to load.');
        return;
    }
    const { $, $$, Fmt, Toast } = window.UI;

    const state = {
        wallet: null,
        recipient: null,
        searchTimer: null,
        sending: false,
    };

    const MBC = 'MBC';
    const num = (v) => Number(v || 0).toLocaleString();
    const idempotencyKey = () =>
        (window.crypto && crypto.randomUUID)
            ? crypto.randomUUID()
            : 'k' + Date.now() + '-' + Math.random().toString(16).slice(2);

    function notify(msg, kind) {
        if (Toast) {
            if (kind === 'error' && Toast.error) return Toast.error(msg);
            if (Toast.success) return Toast.success(msg);
            if (Toast.show) return Toast.show(msg);
            if (typeof Toast === 'function') return Toast(msg);
        }
        alert(msg);
    }

    // ============================================================ load
    async function loadWallet() {
        const r = await Api.coinWallet();
        if (!r.ok) {
            notify(r.error || 'Could not load your wallet', 'error');
            return;
        }
        state.wallet = r.data;
        renderWallet();
    }

    async function loadLeaderboard() {
        const r = await Api.coinLeaderboard({ limit: 10 });
        const box = $('#coin-leaderboard');
        if (!box) return;
        if (!r.ok || !(r.data || []).length) {
            box.innerHTML = '<p class="muted" style="color:#8a9c8c">No earners yet — be the first.</p>';
            return;
        }
        box.innerHTML = (r.data || []).map((row) => `
            <div class="list-row" style="display:flex;align-items:center;gap:10px;padding:8px 0;border-bottom:1px solid #eef2ea">
                <strong style="width:26px;color:${row.is_me ? '#1a3c2e' : '#8a9c8c'}">${row.rank}</strong>
                <span style="flex:1">${escapeHtml(row.full_name || 'Farmer')}${row.county ? `<span style="color:#8a9c8c"> · ${escapeHtml(row.county)}</span>` : ''}</span>
                <strong>${num(row.lifetime_earned)} ${MBC}</strong>
            </div>`).join('');
    }

    // ============================================================ render
    function renderWallet() {
        const w = state.wallet || {};
        const set = (id, value) => { const el = $(id); if (el) el.textContent = value; };
        set('#coin-balance', `${num(w.balance)} ${MBC}`);
        set('#coin-earned', `${num(w.lifetime_earned)} ${MBC}`);
        set('#coin-spent', `${num(w.lifetime_spent)} ${MBC}`);
        set('#coin-status', (w.status || 'active').toUpperCase());

        // Coins become withdrawable, so a mock top-up would mint real value.
        // The server decides whether any rail is enabled; hide the control.
        const panel = $('#coin-topup-panel');
        if (panel) panel.style.display = w.topup_enabled === true ? '' : 'none';

        const tbody = $('#coin-activity-body');
        if (tbody) {
            const rows = w.recent || [];
            if (!rows.length) {
                tbody.innerHTML = '<tr><td colspan="4" style="text-align:center;padding:24px;color:#8a9c8c">No activity yet. Earn coins by logging records and finishing lessons.</td></tr>';
            } else {
                tbody.innerHTML = rows.map((e) => {
                    const delta = Number(e.delta || 0);
                    const positive = delta >= 0;
                    const label = e.counterparty
                        ? (positive ? `From ${escapeHtml(e.counterparty)}` : `To ${escapeHtml(e.counterparty)}`)
                        : (e.note || e.ref_type || e.kind || 'Entry');
                    return `<tr>
                        <td>${formatDate(e.created_at)}</td>
                        <td>${label}</td>
                        <td style="color:#8a9c8c">${escapeHtml(e.kind || '')}</td>
                        <td style="text-align:right;font-weight:700;color:${positive ? '#1e7d34' : '#c0392b'}">
                            ${positive ? '+' : ''}${num(delta)} ${MBC}
                        </td>
                    </tr>`;
                }).join('');
            }
        }

        const rewards = $('#coin-rewards');
        if (rewards) {
            const list = (w.rewards || []);
            rewards.innerHTML = list.length
                ? list.map((r) => `
                    <div style="display:flex;gap:10px;align-items:flex-start;padding:8px 0;border-bottom:1px solid #eef2ea">
                        <span style="background:#eef6ec;color:#1a3c2e;border-radius:8px;padding:2px 8px;font-weight:700;white-space:nowrap">+${num(r.amount)}</span>
                        <div>
                            <div style="font-weight:600">${escapeHtml(r.label)}</div>
                            <div style="color:#8a9c8c;font-size:.85rem">${escapeHtml(r.description || '')}${r.daily_limit ? ` · up to ${r.daily_limit}/day` : ''}</div>
                        </div>
                    </div>`).join('')
                : '<p style="color:#8a9c8c">No rewards configured.</p>';
        }
    }

    // ============================================================ recipient search
    function bindRecipientSearch() {
        const input = $('#coin-recipient-search');
        const results = $('#coin-recipient-results');
        if (!input || !results) return;

        input.addEventListener('input', () => {
            clearTimeout(state.searchTimer);
            const q = input.value.trim();
            if (q.length < 2) { results.innerHTML = ''; return; }
            state.searchTimer = setTimeout(async () => {
                const r = await Api.dmSearchFarmers({ q });
                const farmers = r.ok ? (r.data || []) : [];
                results.innerHTML = farmers.map((f) => `
                    <button type="button" data-farmer-id="${f.id}" data-farmer-name="${escapeHtml(f.full_name || 'Farmer')}"
                        style="display:flex;width:100%;gap:10px;align-items:center;padding:8px;border:0;background:none;cursor:pointer;text-align:left;border-radius:8px">
                        <span style="width:30px;height:30px;border-radius:50%;background:#1a3c2e;color:#e6b422;display:flex;align-items:center;justify-content:center;font-weight:700">${initials(f.full_name)}</span>
                        <span style="flex:1">${escapeHtml(f.full_name || 'Farmer')}<br><small style="color:#8a9c8c">${escapeHtml(f.county || '')}</small></span>
                    </button>`).join('');
                results.querySelectorAll('[data-farmer-id]').forEach((btn) => {
                    btn.addEventListener('click', () => {
                        state.recipient = { id: btn.dataset.farmerId, name: btn.dataset.farmerName };
                        results.innerHTML = '';
                        input.value = state.recipient.name;
                        const chosen = $('#coin-recipient-chosen');
                        if (chosen) chosen.textContent = `Sending to ${state.recipient.name}`;
                    });
                });
            }, 300);
        });
    }

    // ============================================================ actions
    async function send() {
        if (state.sending) return;
        if (!state.recipient) return notify('Choose who you are sending to', 'error');
        const amountEl = $('#coin-amount');
        const noteEl = $('#coin-note');
        const amount = parseInt((amountEl?.value || '').replace(/[^0-9]/g, ''), 10);
        if (!amount || amount < 1) return notify('Enter a whole number of coins', 'error');

        state.sending = true;
        const btn = $('#coin-send');
        if (btn) { btn.disabled = true; btn.textContent = 'Sending…'; }
        try {
            const r = await Api.coinTransfer({
                to_farmer_id: Number(state.recipient.id),
                amount,
                note: (noteEl?.value || '').trim() || undefined,
                // Retry-safe: the same key can never spend twice.
                idempotency_key: idempotencyKey(),
            });
            if (!r.ok) { notify(r.error || 'Transfer failed', 'error'); return; }
            notify(`Sent ${num(amount)} ${MBC} to ${state.recipient.name}`);
            if (amountEl) amountEl.value = '';
            if (noteEl) noteEl.value = '';
            state.recipient = null;
            const chosen = $('#coin-recipient-chosen');
            if (chosen) chosen.textContent = '';
            const search = $('#coin-recipient-search');
            if (search) search.value = '';
            await loadWallet();
            await loadLeaderboard();
        } finally {
            state.sending = false;
            if (btn) { btn.disabled = false; btn.textContent = 'Send coins'; }
        }
    }

    async function topup() {
        const el = $('#coin-topup-amount');
        const amount = parseInt((el?.value || '').replace(/[^0-9]/g, ''), 10);
        if (!amount || amount < 1) return notify('Enter a whole number of coins', 'error');
        const r = await Api.coinTopup({ amount, provider: 'mock', reference: idempotencyKey() });
        if (!r.ok) return notify(r.error || 'Top-up failed', 'error');
        notify(`Topped up ${num(amount)} ${MBC}`);
        if (el) el.value = '';
        await loadWallet();
    }

    async function claimWelcome() {
        const r = await Api.coinEarn({ code: 'welcome_bonus', ref_id: 'welcome' });
        if (!r.ok) return notify(r.error || 'Could not claim', 'error');
        notify(`+${num(r.data?.amount || 0)} ${MBC} welcome bonus`);
        await loadWallet();
    }

    // ============================================================ helpers
    function escapeHtml(s) {
        return String(s == null ? '' : s).replace(/[&<>"']/g, (c) => (
            { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]
        ));
    }

    function initials(name) {
        return String(name || 'F').trim().split(/\s+/).slice(0, 2)
            .map((w) => w[0] || '').join('').toUpperCase();
    }

    function formatDate(raw) {
        if (!raw) return '';
        const d = new Date(String(raw).replace(' ', 'T') + (String(raw).includes('Z') ? '' : 'Z'));
        if (isNaN(d.getTime())) return raw;
        return d.toLocaleDateString(undefined, { day: 'numeric', month: 'short' })
            + ' ' + d.toLocaleTimeString(undefined, { hour: '2-digit', minute: '2-digit' });
    }

    // ============================================================ boot
    document.addEventListener('DOMContentLoaded', () => {
        bindRecipientSearch();
        $('#coin-send')?.addEventListener('click', send);
        $('#coin-topup')?.addEventListener('click', topup);
        $('#coin-claim-welcome')?.addEventListener('click', claimWelcome);
        loadWallet();
        loadLeaderboard();
        setInterval(loadWallet, 30000);
    });
})();
