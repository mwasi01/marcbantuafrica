/**
 * Marcbantu Africa — Marcbantu Coin wallet (web).
 *
 * Internal credits: send, earn, provider checkout/cash-out, ledger and leaderboard.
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
        paymentOptions: null,
        pendingOrderId: null,
        paymentBusy: false,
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
        const topupPanel = $('#coin-topup-panel');
        const cashoutPanel = $('#coin-cashout-panel');
        if (topupPanel) topupPanel.style.display = '';
        if (cashoutPanel) cashoutPanel.style.display = '';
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
        const choice = $('#coin-topup-provider')?.value || '';
        const [provider, currency] = choice.split('|');
        if (!provider || !currency) return notify('No payment provider is currently configured', 'error');
        if (state.paymentBusy) return;
        state.paymentBusy = true;
        const button = $('#coin-topup');
        if (button) { button.disabled = true; button.textContent = 'Creating secure checkout…'; }
        const checkoutWindow = window.open('about:blank', '_blank');
        let checkoutStarted = false;
        try {
            const r = await Api.coinTopup({ amount, provider, currency, idempotency_key: idempotencyKey() });
            if (!r.ok) return notify(r.error || 'Top-up checkout failed', 'error');
            const order = r.data || {};
            const checkout = String(order.checkout_url || '');
            let parsed;
            try { parsed = new URL(checkout); } catch { }
            const trusted = parsed && parsed.protocol === 'https:' && (
                (provider === 'intasend' && ['intasend.com', 'sandbox.intasend.com'].includes(parsed.hostname)) ||
                (provider === 'paystack' && parsed.hostname === 'checkout.paystack.com')
            );
            if (!trusted) return notify('Provider did not return a trusted checkout URL', 'error');
            if (checkoutWindow) checkoutWindow.location.replace(checkout);
            else window.location.assign(checkout);
            checkoutStarted = true;
            state.pendingOrderId = order.id;
            const pending = $('#coin-pending-payment');
            if (pending) pending.style.display = '';
            const message = $('#coin-payment-message');
            if (message) message.textContent = `Checkout opened for ${num(amount)} MBC. Balance is credited after provider confirmation.`;
            if (el) el.value = '';
        } finally {
            if (!checkoutStarted && checkoutWindow) checkoutWindow.close();
            state.paymentBusy = false;
            if (button) { button.disabled = false; button.innerHTML = '<i class="fas fa-wallet"></i> Continue to secure checkout'; }
        }
    }

    async function checkPayment() {
        if (!state.pendingOrderId) return;
        const r = await Api.coinPaymentOrder(state.pendingOrderId);
        if (!r.ok) return notify(r.error || 'Could not check payment status', 'error');
        const status = String(r.data?.status || 'pending');
        const message = $('#coin-payment-message');
        if (message) message.textContent = `Payment status: ${status}.`;
        if (status === 'completed') {
            state.pendingOrderId = null;
            const pending = $('#coin-pending-payment');
            if (pending) pending.style.display = 'none';
            notify('Payment confirmed. MBC added to your wallet.');
            await loadWallet();
        } else if (status === 'failed') {
            state.pendingOrderId = null;
            const pending = $('#coin-pending-payment');
            if (pending) pending.style.display = 'none';
            notify('Payment was not completed.', 'error');
            await loadWallet();
        } else {
            notify(`Payment is ${status}; check again shortly.`);
        }
    }

    async function cashout() {
        const amount = parseInt($('#coin-cashout-amount')?.value || '', 10);
        const account = String($('#coin-cashout-account')?.value || '').replace(/\D/g, '');
        const choice = $('#coin-cashout-market')?.value || '';
        const market = state.paymentOptions?.cashouts?.find((item) =>
            `${item.provider}|${item.country}|${item.currency}|${item.method}` === choice
        );
        if (!market) return notify('Choose an enabled payout market', 'error');
        if (!amount || amount < 1) return notify('Enter a whole number of MBC', 'error');
        if (account.length < 9 || account.length > 24) return notify('Enter a valid payout account', 'error');
        const operatorCode = $('#coin-cashout-operator')?.value || '';
        if ((market.operators || []).length && !operatorCode) return notify('Choose a payout operator', 'error');
        if (!window.confirm(`Request a ${amount} MBC cash-out to the account ending ${account.slice(-4)}?`)) return;
        if (state.paymentBusy) return;
        state.paymentBusy = true;
        const button = $('#coin-cashout');
        if (button) { button.disabled = true; button.textContent = 'Submitting payout…'; }
        try {
            const r = await Api.coinCashout({
                amount,
                provider: market.provider,
                country: market.country,
                currency: market.currency,
                method: market.method,
                account,
                bank_code: market.provider === 'paystack' ? operatorCode : undefined,
                operator_code: market.provider === 'intasend' ? operatorCode : undefined,
                idempotency_key: idempotencyKey(),
            });
            if (!r.ok) return notify(r.error || 'Cash-out request failed', 'error');
            const status = r.data?.status || 'pending';
            const message = $('#coin-cashout-message');
            if (message) message.textContent = `Cash-out ${status}; ${num(amount)} MBC reserved. Destination ${r.data?.destination_mask || `ending ${account.slice(-4)}`}.`;
            notify(`Cash-out ${status}.`);
            $('#coin-cashout-amount').value = '';
            $('#coin-cashout-account').value = '';
            await loadWallet();
        } finally {
            state.paymentBusy = false;
            if (button) { button.disabled = false; button.innerHTML = '<i class="fas fa-money-bill-transfer"></i> Request cash-out'; }
        }
    }

    async function loadPaymentOptions() {
        const r = await Api.coinPaymentOptions();
        if (!r.ok) {
            notify(r.error || 'Could not load payment options', 'error');
            return;
        }
        state.paymentOptions = r.data || {};
        const topups = (state.paymentOptions.topups || []).filter((item) => item.enabled === true);
        const topupSelect = $('#coin-topup-provider');
        if (topupSelect) {
            topupSelect.replaceChildren();
            topups.forEach((item) => {
                const option = document.createElement('option');
                option.value = `${item.provider}|${item.currency}`;
                option.textContent = `${item.provider === 'intasend' ? 'IntaSend' : 'Paystack'} · ${item.currency}`;
                topupSelect.append(option);
            });
            if (!topups.length) {
                const option = document.createElement('option');
                option.value = '';
                option.textContent = 'No provider configured';
                topupSelect.append(option);
                const message = $('#coin-payment-message');
                if (message) message.textContent = 'Online payments are not enabled for this environment.';
            }
        }
        const payouts = (state.paymentOptions.cashouts || []).filter((item) => item.enabled === true);
        const marketSelect = $('#coin-cashout-market');
        if (marketSelect) {
            marketSelect.replaceChildren();
            payouts.forEach((item) => {
                const option = document.createElement('option');
                option.value = `${item.provider}|${item.country}|${item.currency}|${item.method}`;
                option.textContent = `${item.provider === 'intasend' ? 'IntaSend' : 'Paystack'} · ${item.country} · ${item.currency}`;
                marketSelect.append(option);
            });
            if (!payouts.length) {
                const option = document.createElement('option');
                option.value = '';
                option.textContent = 'No payout market configured';
                marketSelect.append(option);
            }
        }
        updateOperators();
    }

    function updateOperators() {
        const selected = String($('#coin-cashout-market')?.value || '');
        const market = state.paymentOptions?.cashouts?.find((item) =>
            `${item.provider}|${item.country}|${item.currency}|${item.method}` === selected
        );
        const wrap = $('#coin-cashout-operator-wrap');
        const select = $('#coin-cashout-operator');
        const operators = market?.operators || [];
        if (wrap) wrap.style.display = operators.length ? '' : 'none';
        if (select) {
            select.replaceChildren();
            operators.forEach((item) => {
                const option = document.createElement('option');
                option.value = item.code;
                option.textContent = item.name;
                select.append(option);
            });
        }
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
        $('#coin-check-payment')?.addEventListener('click', checkPayment);
        $('#coin-cashout')?.addEventListener('click', cashout);
        $('#coin-cashout-market')?.addEventListener('change', updateOperators);
        $('#coin-claim-welcome')?.addEventListener('click', claimWelcome);
        loadWallet();
        loadPaymentOptions();
        loadLeaderboard();
        const returnedOrder = new URLSearchParams(window.location.search).get('payment');
        if (returnedOrder && /^[A-Za-z0-9_-]{1,80}$/.test(returnedOrder)) {
            state.pendingOrderId = returnedOrder;
            const pending = $('#coin-pending-payment');
            if (pending) pending.style.display = '';
            checkPayment();
        }
        setInterval(loadWallet, 30000);
    });
})();
