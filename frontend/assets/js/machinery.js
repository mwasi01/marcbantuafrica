/**
 * Marcbantu Africa - Machinery page.
 *
 * Lists machines with their service state, records work from a live GPS
 * track, logs services, and handles hire requests in both directions.
 *
 * The area a machine worked is computed from the track and the implement
 * width (distance x width), the same rule the server applies, so the number
 * shown here matches what gets stored.
 */
(function () {
    'use strict';

    const $ = (sel) => document.querySelector(sel);
    let machines = [];
    let bookings = { incoming: [], outgoing: [] };
    let recorder = null;   // { watchId, points[], startedAt }

    function toastMsg(message, type) {
        if (window.Toast && window.Toast.show) window.Toast.show(message, type || 'info');
        else console.log('[machinery]', message);
    }

    async function call(promise) {
        const res = await promise;
        if (!res || res.ok === false) throw new Error((res && res.error) || 'Request failed');
        return res.data;
    }

    const BADGE = {
        ok: 'Service OK',
        due_soon: 'Service due soon',
        overdue: 'Service overdue',
    };

    // ------------------------------------------------------------- machines
    function machineCard(m) {
        const s = m.service || {};
        const hours = Number(m.current_hours || 0).toFixed(1);
        const width = m.implement_width_m ? `${m.implement_width_m} m` : 'width not set';
        const el = document.createElement('div');
        el.className = 'mach-card';
        el.innerHTML = `
            <h4>${escapeHtml(m.name)}</h4>
            <div class="meta">
                ${escapeHtml(m.kind || 'machine')}${m.make ? ' · ' + escapeHtml(m.make) : ''}${m.model ? ' ' + escapeHtml(m.model) : ''}<br>
                ${hours} engine hours · ${width}<br>
                ${m.for_hire ? 'Offered for hire' : 'Private'}
            </div>
            <div style="margin-top:8px;display:flex;gap:6px;flex-wrap:wrap">
                <span class="badge ${s.state || 'ok'}">${BADGE[s.state] || 'Service'}</span>
                <span class="badge status">${escapeHtml(m.status || 'available')}</span>
            </div>
            <div class="row-actions">
                <button class="btn-secondary" data-act="work">Record work</button>
                <button class="btn-secondary" data-act="service">Log service</button>
            </div>`;
        el.querySelector('[data-act="work"]').onclick = () => recordWork(m);
        el.querySelector('[data-act="service"]').onclick = () => logService(m);
        return el;
    }

    function renderMachines() {
        const box = $('#machine-list');
        box.innerHTML = '';
        if (!machines.length) {
            box.innerHTML = '<div class="mach-card"><div class="meta">No machines yet. Add your first one.</div></div>';
            return;
        }
        machines.forEach((m) => box.appendChild(machineCard(m)));
    }

    async function loadMachines() {
        machines = (await call(window.Api.listMachinery())) || [];
        renderMachines();
    }

    async function addMachine() {
        const name = prompt('Machine name (e.g. MF 375 tractor)');
        if (!name) return;
        const kind = prompt('Type: tractor, plough, sprayer, harvester, pump, trailer', 'tractor');
        const width = prompt('Working width in metres (for area from a track)', '3');
        const hours = prompt('Current engine hours', '0');
        const rate = prompt('Hire rate per hectare (leave blank if not for hire)', '');
        try {
            await call(window.Api.createMachinery({
                name: name,
                kind: kind || 'tractor',
                implement_width_m: Number(width) || null,
                current_hours: Number(hours) || 0,
                hire_rate_per_ha: rate ? Number(rate) : null,
                for_hire: !!rate,
            }));
            toastMsg('Machine added', 'success');
            await loadMachines();
            await loadHire();
        } catch (err) {
            toastMsg(err.message, 'error');
        }
    }

    // ----------------------------------------------------------- work log
    function recordWork(machine) {
        if (recorder) return stopRecording();

        if (!('geolocation' in navigator)) return toastMsg('This device has no GPS');

        recorder = { watchId: null, points: [], startedAt: new Date().toISOString(), machine };
        let last = null;

        recorder.watchId = navigator.geolocation.watchPosition(
            (pos) => {
                if (pos.coords.accuracy > 30) return;
                const p = { lat: pos.coords.latitude, lon: pos.coords.longitude };
                if (last && window.Geo && Geo.haversine(last, p) < 5) return;
                last = p;
                recorder.points.push(p);
                showRecorder(machine, recorder.points.length);
            },
            () => toastMsg('Could not read GPS', 'error'),
            { enableHighAccuracy: true, maximumAge: 2000, timeout: 15000 }
        );

        showRecorder(machine, 0);
    }

    function showRecorder(machine, count) {
        let bar = $('#rec-bar');
        if (!bar) {
            bar = document.createElement('div');
            bar.id = 'rec-bar';
            bar.style.cssText = 'position:fixed;bottom:18px;left:50%;transform:translateX(-50%);z-index:9999;background:#fff;border:1px solid #e0e7e2;border-radius:14px;padding:12px 16px;box-shadow:0 10px 30px rgba(0,0,0,.15);display:flex;gap:12px;align-items:center';
            document.body.appendChild(bar);
        }
        bar.innerHTML = `
            <span class="rec-pill"><span class="rec-dot"></span> ${escapeHtml(machine.name)} · ${count} points</span>
            <button class="btn-primary" id="rec-stop"><i class="fas fa-stop"></i> Stop &amp; save</button>
            <button class="btn-secondary" id="rec-cancel"><i class="fas fa-times"></i></button>`;
        bar.querySelector('#rec-stop').onclick = () => stopRecording(true);
        bar.querySelector('#rec-cancel').onclick = () => stopRecording(false);
    }

    async function stopRecording(save) {
        if (!recorder) return;
        const { watchId, points, startedAt, machine } = recorder;
        navigator.geolocation.clearWatch(watchId);
        recorder = null;
        const bar = $('#rec-bar');
        if (bar) bar.remove();

        if (!save) return;
        if (points.length < 2) return toastMsg('Not enough points recorded', 'warning');

        const width = machine.implement_width_m;
        const workType = prompt('What was the machine doing?', 'ploughing') || 'field work';
        const hours = prompt('Engine hours for this session (e.g. 1.5)', '1');

        try {
            const out = await call(window.Api.logMachineryUsage(machine.id, {
                track: points,
                implement_width_m: width,
                work_type: workType,
                engine_hours: Number(hours) || null,
                started_at: startedAt,
                ended_at: new Date().toISOString(),
            }));
            const s = (out && out.summary) || {};
            toastMsg(`Logged ${s.area_ha || 0} ha over ${s.distance_m || 0} m`, 'success');
            await loadMachines();
        } catch (err) {
            toastMsg(err.message, 'error');
        }
    }

    // ------------------------------------------------------------ service
    async function logService(machine) {
        const type = prompt('Service type (oil, filter, tyres, repair)', 'oil');
        if (!type) return;
        const cost = prompt('Cost (optional)', '');
        try {
            const out = await call(window.Api.addMachineryService(machine.id, {
                service_type: type,
                cost: cost ? Number(cost) : null,
            }));
            toastMsg(`Service logged. Next due at ${out.next_due_hours} h`, 'success');
            await loadMachines();
        } catch (err) {
            toastMsg(err.message, 'error');
        }
    }

    // --------------------------------------------------------------- hire
    function hireCard(m) {
        const el = document.createElement('div');
        el.className = 'mach-card';
        el.innerHTML = `
            <h4>${escapeHtml(m.name)}</h4>
            <div class="meta">
                ${escapeHtml(m.kind || 'machine')}${m.power_hp ? ' · ' + m.power_hp + ' hp' : ''}<br>
                Owner: ${escapeHtml(m.owner_name || '—')}${m.owner_county ? ' (' + escapeHtml(m.owner_county) + ')' : ''}<br>
                ${m.hire_rate_per_ha ? m.hire_rate_per_ha + ' per hectare' : 'Rate on request'}
            </div>
            <div class="row-actions">
                <button class="btn-primary" data-act="book">Request</button>
            </div>`;
        el.querySelector('[data-act="book"]').onclick = () => requestHire(m);
        return el;
    }

    function renderHire(list) {
        const box = $('#hire-list');
        box.innerHTML = '';
        if (!list.length) {
            box.innerHTML = '<div class="mach-card"><div class="meta">No machines offered for hire nearby yet.</div></div>';
            return;
        }
        list.forEach((m) => box.appendChild(hireCard(m)));
    }

    async function loadHire() {
        try {
            renderHire((await call(window.Api.machineryForHire())) || []);
        } catch (err) {
            renderHire([]);
        }
    }

    async function requestHire(machine) {
        const ha = prompt('How many hectares?', '1');
        if (!ha) return;
        const when = prompt('When? (e.g. 2026-11-20 or any time)', '');
        const msg = prompt('Message to the owner (optional)', '');
        try {
            const out = await call(window.Api.requestMachinery(machine.id, {
                hectares: Number(ha) || null,
                scheduled_for: when || null,
                message: msg || null,
            }));
            toastMsg(out.quoted_cost ? `Request sent — about ${out.quoted_cost}` : 'Request sent', 'success');
            await loadBookings();
        } catch (err) {
            toastMsg(err.message, 'error');
        }
    }

    // ------------------------------------------------------------ bookings
    function bookingRow(b, incoming) {
        const el = document.createElement('div');
        el.className = 'mach-card';
        el.style.marginBottom = '10px';
        const who = incoming ? `from ${escapeHtml(b.requester_name || 'farmer')}` : `to ${escapeHtml(b.owner_name || 'owner')}`;
        const actions = incoming
            ? (b.status === 'requested'
                ? `<button class="btn-primary" data-act="accept">Accept</button>
                   <button class="btn-secondary" data-act="decline">Decline</button>`
                : b.status === 'accepted'
                    ? `<button class="btn-primary" data-act="complete">Mark done</button>`
                    : '')
            : (b.status === 'requested' || b.status === 'accepted'
                ? `<button class="btn-secondary" data-act="cancel">Cancel</button>` : '');

        el.innerHTML = `
            <h4>${escapeHtml(b.machine_name || 'Machine')} <span class="badge status">${escapeHtml(b.status)}</span></h4>
            <div class="meta">
                ${who} · ${escapeHtml(b.work_type || 'work')}<br>
                ${b.hectares ? b.hectares + ' ha · ' : ''}${b.quoted_cost ? 'quote ' + b.quoted_cost : ''}
                ${b.scheduled_for ? '<br>For ' + escapeHtml(b.scheduled_for) : ''}
            </div>
            <div class="row-actions">${actions}</div>`;

        const act = async (action) => {
            try {
                await call(window.Api.respondMachineryBooking(b.id, action));
                toastMsg(`Booking ${action}`, 'success');
                await loadBookings();
                await loadMachines();
            } catch (err) {
                toastMsg(err.message, 'error');
            }
        };
        el.querySelector('[data-act="accept"]')?.addEventListener('click', () => act('accepted'));
        el.querySelector('[data-act="decline"]')?.addEventListener('click', () => act('declined'));
        el.querySelector('[data-act="complete"]')?.addEventListener('click', () => act('completed'));
        el.querySelector('[data-act="cancel"]')?.addEventListener('click', () => act('cancelled'));
        return el;
    }

    function renderBookings() {
        const box = $('#bookings');
        box.innerHTML = '';
        const groups = [
            ['Incoming', bookings.incoming, true],
            ['Outgoing', bookings.outgoing, false],
        ];
        let any = false;
        groups.forEach(([label, list, incoming]) => {
            if (!list || !list.length) return;
            any = true;
            const h = document.createElement('div');
            h.style.cssText = 'font-size:12px;font-weight:700;color:#6b7c72;margin:10px 0 8px';
            h.textContent = label.toUpperCase();
            box.appendChild(h);
            list.forEach((b) => box.appendChild(bookingRow(b, incoming)));
        });
        if (!any) box.innerHTML = '<div class="mach-card"><div class="meta">No bookings yet.</div></div>';
    }

    async function loadBookings() {
        try {
            const data = await call(window.Api.listMachineryBookings());
            bookings = data || { incoming: [], outgoing: [] };
        } catch (err) {
            bookings = { incoming: [], outgoing: [] };
        }
        renderBookings();
    }

    // ---------------------------------------------------------------- misc
    function escapeHtml(s) {
        return String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({
            '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
        }[c]));
    }

    function boot() {
        $('#add-btn').addEventListener('click', addMachine);
        loadMachines().catch(() => {});
        loadHire();
        loadBookings();
    }

    window.addEventListener('load', boot);
})();
