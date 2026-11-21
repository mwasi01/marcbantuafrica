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
    let farms = [];
    let bookings = { incoming: [], outgoing: [] };
    let recorder = null;   // { watchId, points[], startedAt }
    let premiumAgriTech = false;
    let premiumAccessError = '';

    function toastMsg(message, type) {
        if (window.Toast && window.Toast.show) window.Toast.show(message, type || 'info');
        else console.log('[machinery]', message);
    }

    async function call(promise) {
        const res = await promise;
        if (!res || res.ok === false) throw new Error((res && res.error) || 'Request failed');
        return res.data;
    }

    async function loadPremiumAccess() {
        const result = await Api.subscription();
        premiumAccessError = !result || !result.ok
            ? (result && result.error) || 'Could not verify premium feature access.'
            : '';
        premiumAgriTech = !!(result && result.ok &&
            result.data && result.data.features &&
            result.data.features.advanced_agritech === true);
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
        const simulator = document.createElement('div');
        simulator.className = 'mission-note';
        simulator.style.cssText = 'margin-top:10px;padding:10px;border-radius:8px;background:#f5f7f4;color:#53665b;font-size:13px';
        if (premiumAgriTech) {
            simulator.textContent = 'Premium internal simulator. Commands update simulated machine state only; no tractor or OEM controller is connected.';
            const commandRow = document.createElement('div');
            commandRow.className = 'row-actions';
            const select = document.createElement('select');
            select.setAttribute('aria-label', 'Internal tractor simulator command');
            [['start', 'Start'], ['pause', 'Pause'], ['stop', 'Stop'], ['emergency_stop', 'Emergency stop']]
                .forEach(([value, label]) => {
                    const option = document.createElement('option');
                    option.value = value;
                    option.textContent = label;
                    select.appendChild(option);
                });
            const simulate = document.createElement('button');
            simulate.type = 'button';
            simulate.className = 'btn-secondary';
            simulate.textContent = 'Run in simulator';
            simulate.onclick = () => simulateMachineCommand(m, select.value, simulator);
            const audit = document.createElement('button');
            audit.type = 'button';
            audit.className = 'btn-secondary';
            audit.textContent = 'Read simulator audit';
            audit.onclick = () => showMachineAudit(m, simulator);
            commandRow.append(select, simulate, audit);
            el.append(simulator, commandRow);
        } else {
            simulator.textContent = premiumAccessError ||
                'Premium tractor simulator · Pro or Business plan required.';
            el.appendChild(simulator);
        }
        el.querySelector('[data-act="work"]').onclick = () => recordWork(m);
        el.querySelector('[data-act="service"]').onclick = () => logService(m);
        return el;
    }

    async function simulateMachineCommand(machine, command, status) {
        if (window.prompt(`Simulation only. Type SIMULATE to log "${command}".`) !== 'SIMULATE') return;
        try {
            const result = await call(Api.simulateMachineryControl(machine.id, {
                mode: 'simulation',
                command,
                confirmation: 'SIMULATE',
            }));
            const state = result.simulator && result.simulator.state;
            status.textContent = `Internal simulator state: ${state || command}. No tractor was contacted.`;
        } catch (error) {
            status.textContent = error.message || 'Could not record simulation event.';
            status.style.color = '#b42318';
        }
    }

    async function showMachineAudit(machine, status) {
        try {
            const events = (await call(Api.listMachineryControls(machine.id))) || [];
            status.textContent = events.length
                ? `Latest simulated command: ${events[0].command} · ${events[0].created_at}. Hardware dispatch is disabled.`
                : 'No simulated command events yet.';
        } catch (error) {
            status.textContent = error.message || 'Could not load command audit.';
            status.style.color = '#b42318';
        }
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
        renderMachineOptions();
    }

    // ------------------------------------------------------- field job plans
    function addOption(select, value, label) {
        const option = document.createElement('option');
        option.value = value;
        option.textContent = label;
        select.appendChild(option);
    }

    function renderMachineOptions() {
        const select = $('#job-machine');
        if (!select) return;
        const previous = select.value;
        select.replaceChildren();
        if (!machines.length) {
            addOption(select, '', 'Add a machine first');
            select.disabled = true;
            $('#save-job-plan').disabled = true;
            return;
        }
        select.disabled = false;
        machines.forEach((machine) => addOption(select, machine.id, machine.name));
        if (machines.some((machine) => String(machine.id) === previous)) select.value = previous;
        $('#save-job-plan').disabled = !farms.length;
        setPlanWidth();
    }

    function renderFarmOptions() {
        const select = $('#job-farm');
        select.replaceChildren();
        if (!farms.length) {
            addOption(select, '', 'Create a farm first');
            select.disabled = true;
            $('#save-job-plan').disabled = true;
            return;
        }
        select.disabled = false;
        farms.forEach((farm) => addOption(select, farm.id, farm.name));
        $('#save-job-plan').disabled = !machines.length;
    }

    async function loadJobPlots() {
        const select = $('#job-plot');
        select.replaceChildren();
        addOption(select, '', 'No plot selected');
        const farmId = Number($('#job-farm').value);
        if (!farmId) return;
        const plots = (await call(Api.listPlots(farmId))) || [];
        plots.forEach((plot) => addOption(select, plot.id, plot.name));
    }

    function setPlanWidth() {
        const machine = machines.find((item) => String(item.id) === $('#job-machine').value);
        const width = $('#job-width');
        if (machine && machine.implement_width_m && !width.value) {
            width.value = machine.implement_width_m;
        }
    }

    async function loadJobPlanner() {
        farms = (await call(Api.listFarms())) || [];
        renderFarmOptions();
        renderMachineOptions();
        await loadJobPlots();
    }

    function downloadPlan(plan) {
        const blob = new Blob([JSON.stringify(plan, null, 2)], { type: 'application/json' });
        const url = URL.createObjectURL(blob);
        const link = document.createElement('a');
        link.href = url;
        link.download = `marcbantu-field-plan-${plan.id || Date.now()}.json`;
        link.click();
        setTimeout(() => URL.revokeObjectURL(url), 1000);
    }

    async function saveJobPlan(event) {
        event.preventDefault();
        const form = $('#job-plan-form');
        if (!form.reportValidity()) return;

        const values = new FormData(form);
        const machine = machines.find((item) => String(item.id) === values.get('machine_id'));
        const farm = farms.find((item) => String(item.id) === values.get('farm_id'));
        if (!machine || !farm) {
            $('#job-plan-status').textContent = 'Select an existing machine and farm.';
            return;
        }
        const plot = (await call(Api.listPlots(farm.id)) || [])
            .find((item) => String(item.id) === values.get('plot_id'));
        const operation = values.get('work_type');
        const plan = {
            schema: 'marcbantu-field-work-plan-v1',
            created_at: new Date().toISOString(),
            machine: {
                id: machine.id,
                name: machine.name,
                make: machine.make || null,
                model: machine.model || null,
                implement_width_m: Number(values.get('implement_width_m')) || null,
            },
            farm: { id: farm.id, name: farm.name },
            plot: plot ? { id: plot.id, name: plot.name } : null,
            operation,
            scheduled_for: values.get('scheduled_for') || null,
            target_hectares: Number(values.get('hectares')),
            settings: {
                depth_cm: values.get('depth_cm') ? Number(values.get('depth_cm')) : null,
                rate_kg_ha: values.get('rate_kg_ha') ? Number(values.get('rate_kg_ha')) : null,
            },
            operator_confirmation_required: true,
            machine_control_file: false,
            control_mode: 'simulation_only',
            notice: 'Planning document only. Not transmitted to or executable by tractor software.',
        };
        const description = [
            `Operator-reviewed tractor work plan for ${machine.name}.`,
            `Plot: ${plot ? plot.name : 'not selected'}.`,
            `Operation: ${operation}; target: ${plan.target_hectares} ha.`,
            `Width: ${plan.machine.implement_width_m || 'not set'} m; depth: ${plan.settings.depth_cm ?? 'not set'} cm.`,
            `Rate: ${plan.settings.rate_kg_ha ?? 'not set'} kg/ha.`,
            `Plan reference: ${plan.schema}; saved ${plan.created_at}.`,
            'This task is not a tractor control program; the operator must confirm the work on the machine.',
        ].join('\n');

        const button = $('#save-job-plan');
        const status = $('#job-plan-status');
        button.disabled = true;
        status.style.color = '';
        status.textContent = 'Saving field task…';
        try {
            const task = await call(Api.createTask({
                farm_id: farm.id,
                plot_id: plot ? plot.id : null,
                title: `${operation.charAt(0).toUpperCase()}${operation.slice(1)} · ${machine.name}`,
                description,
                due_date: plan.scheduled_for,
                priority: 'medium',
            }));
            plan.id = task.id;
            downloadPlan(plan);
            status.textContent = `Saved as farm task #${task.id}; downloaded a review copy. Nothing was sent to the tractor.`;
        } catch (error) {
            status.textContent = error.message || 'Could not save this field plan.';
            status.style.color = '#b42318';
        } finally {
            button.disabled = false;
        }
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
        $('#job-plan-form').addEventListener('submit', saveJobPlan);
        $('#job-farm').addEventListener('change', () => {
            loadJobPlots().catch((error) => {
                $('#job-plan-status').textContent = error.message || 'Could not load plots.';
            });
        });
        $('#job-machine').addEventListener('change', setPlanWidth);
        Promise.all([loadMachines(), loadPremiumAccess()])
            .then(() => {
                renderMachines();
                return loadJobPlanner();
            })
            .catch((error) => {
                $('#job-plan-status').textContent = error.message || 'Could not load farm or machine data.';
            });
        loadHire();
        loadBookings();
    }

    window.addEventListener('load', boot);
})();
