/**
 * Marcbantu Africa — drone mission manager.
 *
 * This records flights and uploads imagery. Processing remains an external
 * service; the UI only reports mission readiness and stored outputs.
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

        if (mission.readiness && mission.readiness.reasons && mission.readiness.reasons.length) {
            const note = appendText(card, 'div', mission.readiness.reasons.join('. '), 'mission-note');
            note.style.marginTop = '10px';
        }
        if (mission.status === 'ready') {
            const note = appendText(
                card,
                'div',
                'Photo minimum reached. The mission is ready for processing, but no photogrammetry or crop-health processor is connected yet.',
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
        card.appendChild(actions);
        return card;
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
            for (let i = 0; i < files.length; i++) {
                const file = files[i];
                statusMessage(`Uploading ${i + 1} of ${files.length}: ${file.name}`);
                const uploaded = await call(Api.uploadFile(file, {
                    farm_id: mission.farm_id,
                    entity: 'drone_mission',
                    entity_id: mission.id,
                }));
                await call(Api.addDroneMissionAsset(mission.id, {
                    upload_id: uploaded.id,
                    kind: 'photo',
                }));
            }
            statusMessage('Photos uploaded.');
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
