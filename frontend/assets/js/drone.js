/**
 * Marcbantu Africa — drone mission manager.
 *
 * This records flights, estimates RGB greenness locally, and exposes
 * planning-only plus simulation-only controls. It never commands hardware.
 */
(function () {
    'use strict';

    const $ = (selector) => document.querySelector(selector);
    const form = $('#mission-form');
    let farms = [];

    async function call(promise) {
        const res = await promise;
        if (!res || res.ok === false) throw new Error((res && res.error) || 'Request failed');
        return res.data;
    }

    function statusMessage(text, isError) {
        const el = $('#mission-form-status');
        el.textContent = text || '';
        el.style.color = isError ? '#b42318' : '';
    }

    function addOption(select, value, label) {
        const option = document.createElement('option');
        option.value = value;
        option.textContent = label;
        select.appendChild(option);
    }

    async function loadFarms() {
        farms = (await call(Api.listFarms())) || [];
        const farmSelect = $('#mission-farm');
        farmSelect.replaceChildren();
        if (!farms.length) {
            addOption(farmSelect, '', 'Create a farm first');
            farmSelect.disabled = true;
            $('#create-mission-btn').disabled = true;
            return;
        }
        farmSelect.disabled = false;
        farms.forEach((farm) => addOption(farmSelect, farm.id, farm.name));
        await loadPlots();
    }

    async function loadPlots() {
        const farmId = Number($('#mission-farm').value);
        const select = $('#mission-plot');
        select.replaceChildren();
        addOption(select, '', 'No plot selected');
        if (!farmId) return;
        const plots = (await call(Api.listPlots(farmId))) || [];
        plots.forEach((plot) => addOption(select, plot.id, plot.name));
    }

    function appendText(parent, tag, text, className) {
        const element = document.createElement(tag);
        element.textContent = text;
        if (className) element.className = className;
        parent.appendChild(element);
        return element;
    }

    function formatDate(value) {
        if (!value) return 'Date not recorded';
        const date = new Date(value);
        return Number.isNaN(date.getTime()) ? value : date.toLocaleDateString();
    }

    async function analyzeRgb(file) {
        const bitmap = await createImageBitmap(file);
        try {
            const scale = Math.min(1, 256 / Math.max(bitmap.width, bitmap.height));
            const width = Math.max(1, Math.round(bitmap.width * scale));
            const height = Math.max(1, Math.round(bitmap.height * scale));
            const canvas = document.createElement('canvas');
            canvas.width = width;
            canvas.height = height;
            const context = canvas.getContext('2d', { willReadFrequently: true });
            if (!context) throw new Error('Image analysis is unavailable in this browser.');
            context.drawImage(bitmap, 0, 0, width, height);
            const pixels = context.getImageData(0, 0, width, height).data;
            let total = 0;
            let green = 0;
            let samples = 0;
            for (let i = 0; i < pixels.length; i += 4) {
                if (pixels[i + 3] < 128) continue;
                const red = pixels[i];
                const g = pixels[i + 1];
                const blue = pixels[i + 2];
                const denominator = g + red - blue;
                if (denominator <= 0) continue;
                total += Math.max(-1, Math.min(1, (g - red) / denominator));
                if (g > red * 1.08 && g > blue * 1.08) green++;
                samples++;
            }
            if (!samples) throw new Error('No usable image pixels were found.');
            return {
                method: 'vari_rgb_v1',
                mean_vari: total / samples,
                green_fraction: green / samples,
                sample_count: samples,
            };
        } finally {
            bitmap.close();
        }
    }

    function downloadPlan(mission) {
        const plan = {
            title: mission.name || 'Drone survey',
            platform: mission.planning?.platform || mission.platform || 'manual',
            status: 'planning_only',
            executable: false,
            dispatch_enabled: false,
            survey: mission.planning?.parameters || {},
            estimate: mission.planning?.estimate || null,
            preflight_checks: mission.planning?.preflight_checks || [],
        };
        const url = URL.createObjectURL(new Blob([JSON.stringify(plan, null, 2)], {
            type: 'application/json',
        }));
        const link = document.createElement('a');
        link.href = url;
        link.download = `drone-plan-${mission.id}.json`;
        link.click();
        window.setTimeout(() => URL.revokeObjectURL(url), 1000);
    }

    function missionCard(mission) {
        const card = document.createElement('article');
        card.className = 'mission-card';

        const head = document.createElement('div');
        head.className = 'mission-head';
        const title = document.createElement('div');
        appendText(title, 'h3', mission.name || 'Drone mission');
        appendText(
            title,
            'div',
            `${mission.farm_name || 'Farm'}${mission.plot_name ? ' · ' + mission.plot_name : ''} · ${formatDate(mission.flown_at)}`,
            'mission-meta'
        );
        head.appendChild(title);
        const status = appendText(head, 'span', mission.status || 'uploading', 'mission-status');
        if (mission.status === 'ready') status.classList.add('ready');
        card.appendChild(head);

        const photos = Number(mission.photo_count || 0);
        appendText(
            card,
            'div',
            `${photos} photo${photos === 1 ? '' : 's'} · ${mission.area_ha ? Number(mission.area_ha).toFixed(2) + ' ha' : 'area not recorded'}`,
            'mission-meta'
        );
        if (mission.rgb_health) {
            appendText(
                card,
                'div',
                `RGB greenness proxy: ${Number(mission.rgb_health.mean_vari).toFixed(3)} · ${mission.rgb_health.photos_analyzed} photo(s). Not NDVI or a crop diagnosis.`,
                'mission-note'
            );
        }

        if (mission.readiness && mission.readiness.reasons && mission.readiness.reasons.length) {
            const note = appendText(card, 'div', mission.readiness.reasons.join('. '), 'mission-note');
            note.style.marginTop = '10px';
        }
        if (mission.status === 'ready') {
            const note = appendText(
                card,
                'div',
                'Photo minimum reached. This does not mean photogrammetry or calibrated multispectral crop analysis has run.',
                'mission-note'
            );
            note.style.marginTop = '10px';
        }

        const assetBox = document.createElement('div');
        assetBox.className = 'mission-assets';
        (mission.assets || []).forEach((asset) => {
            if (!asset.url) return;
            if (asset.kind !== 'photo') {
                const product = document.createElement('a');
                product.href = asset.url;
                product.target = '_blank';
                product.rel = 'noopener noreferrer';
                product.textContent = `Open ${asset.kind} product`;
                assetBox.appendChild(product);
                return;
            }
            const link = document.createElement('a');
            link.href = asset.url;
            link.target = '_blank';
            link.rel = 'noopener noreferrer';
            link.title = 'Open uploaded flight photo';
            const image = document.createElement('img');
            image.src = asset.url;
            image.alt = 'Uploaded flight photo';
            image.loading = 'lazy';
            image.width = 100;
            image.height = 72;
            image.style.cssText = 'object-fit:cover;border-radius:8px;border:1px solid #e0e7e2';
            link.appendChild(image);
            assetBox.appendChild(link);
        });
        if (assetBox.childElementCount) card.appendChild(assetBox);

        const actions = document.createElement('div');
        actions.className = 'mission-actions';
        const planButton = document.createElement('button');
        planButton.type = 'button';
        planButton.className = 'btn-secondary';
        planButton.textContent = 'Export planning brief';
        planButton.addEventListener('click', () => downloadPlan(mission));
        actions.appendChild(planButton);
        const label = document.createElement('label');
        label.className = 'btn-secondary';
        label.textContent = 'Add photos';
        const input = document.createElement('input');
        input.type = 'file';
        input.accept = 'image/*';
        input.multiple = true;
        input.hidden = true;
        input.addEventListener('change', () => {
            if (input.files && input.files.length) uploadPhotos(mission, input.files, input);
        });
        label.appendChild(input);
        actions.appendChild(label);
        const telemetryButton = document.createElement('button');
        telemetryButton.type = 'button';
        telemetryButton.className = 'btn-secondary';
        telemetryButton.textContent = 'Add simulated telemetry';
        telemetryButton.addEventListener('click', () => simulateTelemetry(mission));
        actions.appendChild(telemetryButton);
        const control = document.createElement('select');
        control.setAttribute('aria-label', 'Simulation-only drone command');
        [['hold', 'Hold'], ['resume', 'Resume'], ['return_to_home', 'Return to home'], ['land', 'Land'], ['emergency_stop', 'Emergency stop']]
            .forEach(([value, name]) => addOption(control, value, name));
        actions.appendChild(control);
        const controlButton = document.createElement('button');
        controlButton.type = 'button';
        controlButton.className = 'btn-secondary';
        controlButton.textContent = 'Simulate command';
        controlButton.addEventListener('click', () => simulateCommand(mission, control.value));
        actions.appendChild(controlButton);
        const history = document.createElement('button');
        history.type = 'button';
        history.className = 'btn-secondary';
        history.textContent = 'Read telemetry & audit';
        history.addEventListener('click', () => showMissionHistory(mission, card));
        actions.appendChild(history);
        card.appendChild(actions);
        return card;
    }

    async function simulateTelemetry(mission) {
        try {
            await call(Api.addDroneTelemetry(mission.id, {
                source: 'simulator',
                flight_state: 'simulated',
                battery_pct: 100,
                speed_mps: 0,
            }));
            statusMessage('Simulated telemetry recorded; no aircraft was contacted.');
        } catch (error) {
            statusMessage(error.message || 'Could not record simulated telemetry.', true);
        }
    }

    async function simulateCommand(mission, command) {
        if (window.prompt(`Simulation only. Type SIMULATE to log "${command}".`) !== 'SIMULATE') return;
        try {
            await call(Api.simulateDroneControl(mission.id, {
                mode: 'simulation',
                command,
                confirmation: 'SIMULATE',
            }));
            statusMessage('Simulation event saved; no drone or flight controller was contacted.');
            await loadMissions();
        } catch (error) {
            statusMessage(error.message || 'Could not save simulation event.', true);
        }
    }

    async function showMissionHistory(mission, card) {
        try {
            const [telemetry, controls] = await Promise.all([
                call(Api.listDroneTelemetry(mission.id)),
                call(Api.listDroneControls(mission.id)),
            ]);
            const box = document.createElement('div');
            box.className = 'mission-note';
            const sample = telemetry[0];
            const latest = sample
                ? `Latest telemetry: ${sample.source}, ${sample.flight_state || 'unknown'} state` +
                    `${sample.battery_pct == null ? '' : `, ${sample.battery_pct}% battery`} · ${sample.recorded_at}`
                : 'No telemetry samples recorded.';
            const audit = controls.length
                ? `Last simulated command: ${controls[0].command} · ${controls[0].created_at}`
                : 'No simulated commands recorded.';
            box.textContent = `${latest}. ${audit} Hardware control is disabled.`;
            const old = card.querySelector('.mission-history');
            if (old) old.remove();
            box.classList.add('mission-history');
            card.appendChild(box);
        } catch (error) {
            statusMessage(error.message || 'Could not load telemetry history.', true);
        }
    }

    async function loadMissions() {
        const box = $('#mission-list');
        box.replaceChildren();
        appendText(box, 'div', 'Loading missions…', 'mission-note');
        try {
            const missions = (await call(Api.listDroneMissions())) || [];
            box.replaceChildren();
            if (!missions.length) {
                appendText(box, 'div', 'No missions yet. Create one above to upload a flight.', 'mission-note');
                return;
            }
            missions.forEach((mission) => box.appendChild(missionCard(mission)));
        } catch (error) {
            box.replaceChildren();
            appendText(box, 'div', error.message || 'Could not load drone missions.', 'mission-note');
        }
    }

    async function uploadPhotos(mission, files, input) {
        input.disabled = true;
        try {
            let analysisUnavailable = 0;
            for (let i = 0; i < files.length; i++) {
                const file = files[i];
                statusMessage(`Uploading ${i + 1} of ${files.length}: ${file.name}`);
                let rgbAnalysis = null;
                try {
                    rgbAnalysis = await analyzeRgb(file);
                } catch (analysisError) {
                    console.warn('RGB greenness estimate unavailable:', analysisError);
                }
                if (!rgbAnalysis) analysisUnavailable++;
                const uploaded = await call(Api.uploadFile(file, {
                    farm_id: mission.farm_id,
                    entity: 'drone_mission',
                    entity_id: mission.id,
                }));
                await call(Api.addDroneMissionAsset(mission.id, {
                    upload_id: uploaded.id,
                    kind: 'photo',
                    ...(rgbAnalysis ? { rgb_analysis: rgbAnalysis } : {}),
                }));
            }
            statusMessage(
                analysisUnavailable
                    ? `Photos uploaded; RGB estimate unavailable for ${analysisUnavailable} photo(s).`
                    : 'Photos uploaded and RGB greenness estimates saved.'
            );
            await loadMissions();
        } catch (error) {
            statusMessage(error.message || 'Photo upload failed.', true);
            await loadMissions();
        } finally {
            input.disabled = false;
            input.value = '';
        }
    }

    async function createMission(event) {
        event.preventDefault();
        if (!form.reportValidity()) return;

        const values = new FormData(form);
        const missionData = {
            farm_id: Number(values.get('farm_id')),
            plot_id: values.get('plot_id') ? Number(values.get('plot_id')) : null,
            name: String(values.get('name') || '').trim(),
            flown_at: values.get('flown_at') || null,
            area_ha: values.get('area_ha') ? Number(values.get('area_ha')) : null,
            altitude_m: values.get('altitude_m') ? Number(values.get('altitude_m')) : null,
            overlap_pct: values.get('overlap_pct') ? Number(values.get('overlap_pct')) : null,
            platform: String(values.get('platform') || 'manual'),
            notes: String(values.get('notes') || '').trim(),
        };
        const files = Array.from(values.getAll('photos')).filter((item) => item instanceof File && item.size);
        const button = $('#create-mission-btn');
        button.disabled = true;
        try {
            statusMessage('Creating mission…');
            const mission = await call(Api.createDroneMission(missionData));
            if (files.length) await uploadPhotos(mission, files, { disabled: false, value: '' });
            else statusMessage('Mission created.');
            form.reset();
            await loadPlots();
            await loadMissions();
        } catch (error) {
            statusMessage(error.message || 'Could not create mission.', true);
        } finally {
            button.disabled = false;
        }
    }

    function boot() {
        $('#mission-farm').addEventListener('change', () => {
            loadPlots().catch((error) => statusMessage(error.message, true));
        });
        form.addEventListener('submit', createMission);
        loadFarms().catch((error) => statusMessage(error.message || 'Could not load farms.', true));
        loadMissions();
    }

    window.addEventListener('load', boot);
})();
