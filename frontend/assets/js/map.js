/**
 * Marcbantu Africa - Farm Map.
 *
 * Lets a farmer draw or walk a plot boundary, see its true geodesic area
 * live, and save it. Saving calls PUT /api/plots/:id/geometry; the server
 * recomputes the same numbers with the Python engine, so a mismatch would
 * show up as the area changing slightly on save.
 *
 * Street tiles default to OpenStreetMap. The satellite option uses NASA
 * GIBS MODIS Terra imagery; it is a delayed, regional overview, not live
 * parcel-resolution data.
 */
(function () {
    'use strict';

    const $ = (sel) => document.querySelector(sel);

    let map = null;
    let farms = [];
    let plots = [];
    let selectedFarmId = null;
    let selectedPlot = null;
    let draft = [];            // [{lat, lng}]
    let mode = 'idle';         // idle | draw | walk
    let watchId = null;
    let rgbOverlayEnabled = false;

    const SOURCE_PLOTS = 'plots';
    const SOURCE_DRAFT = 'draft';

    // --------------------------------------------------------------- helpers
    /** Unwraps the {ok, data, error} envelope and throws on failure. */
    async function call(promise) {
        const res = await promise;
        if (!res || res.ok === false) {
            throw new Error((res && res.error) || 'Request failed');
        }
        return res.data;
    }

    function toastMsg(message, type) {
        if (window.Toast && typeof window.Toast.show === 'function') {
            window.Toast.show(message, type || 'info');
        } else {
            console.log('[map]', message);
        }
    }

    function setModeBadge(text) { const el = $('#mode-badge'); if (el) el.textContent = text; }
    function setHint(text) { const el = $('#hint'); if (el) el.textContent = text || ''; }

    function emptyFC() { return { type: 'FeatureCollection', features: [] }; }

    function satelliteDate() {
        // GIBS daily imagery can lag acquisition by a few days.
        return new Date(Date.now() - 3 * 24 * 60 * 60 * 1000).toISOString().slice(0, 10);
    }

    function satelliteProvider() {
        const date = satelliteDate();
        if (window.MARC_SATELLITE_TILES) {
            return {
                tiles: window.MARC_SATELLITE_TILES.replace('{date}', date),
                attribution: window.MARC_SATELLITE_ATTRIBUTION || 'Configured satellite imagery provider',
                label: window.MARC_SATELLITE_LABEL || 'Configured provider; resolution varies',
                date: window.MARC_SATELLITE_DATE ||
                    (window.MARC_SATELLITE_TILES.indexOf('{date}') >= 0 ? date : 'provider supplied'),
            };
        }
        return {
            tiles: 'https://gibs.earthdata.nasa.gov/wmts/epsg3857/best/' +
                'MODIS_Terra_CorrectedReflectance_TrueColor/default/' + date +
                '/GoogleMapsCompatible_Level9/{z}/{y}/{x}.jpg',
            attribution: 'NASA EOSDIS Worldview / GIBS · MODIS Terra',
            label: 'daily NASA Terra MODIS composite (~250 m)',
            date: date,
        };
    }

    // ------------------------------------------------------------- map setup
    function tileStyle() {
        const template = window.MARC_MAP_TILES || 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
        const satellite = satelliteProvider();
        return {
            version: 8,
            sources: {
                base: {
                    type: 'raster',
                    tiles: [template],
                    tileSize: 256,
                    maxzoom: 19,
                    attribution: 'OpenStreetMap contributors',
                },
                satellite: {
                    type: 'raster',
                    tiles: [satellite.tiles],
                    tileSize: 256,
                    maxzoom: Number(window.MARC_SATELLITE_MAX_ZOOM) ||
                        (window.MARC_SATELLITE_TILES ? 19 : 9),
                    attribution: satellite.attribution,
                },
            },
            layers: [
                { id: 'base', type: 'raster', source: 'base' },
                {
                    id: 'satellite-base',
                    type: 'raster',
                    source: 'satellite',
                    layout: { visibility: 'none' },
                },
            ],
        };
    }

    function setBaseLayer(layer) {
        if (!map || !map.getLayer('base') || !map.getLayer('satellite-base')) {
            setHint('Satellite imagery is unavailable while an offline map style is active');
            $('#base-layer-select').value = 'street';
            return;
        }
        const satellite = layer === 'satellite';
        map.setLayoutProperty('base', 'visibility', satellite ? 'none' : 'visible');
        map.setLayoutProperty('satellite-base', 'visibility', satellite ? 'visible' : 'none');
        setHint(satellite
            ? 'NASA Terra MODIS daily imagery; about 250 m resolution and not live'
            : '');
    }

    function initMap() {
        map = new maplibregl.Map({
            container: 'map',
            style: tileStyle(),
            center: [36.8219, -1.2921],   // Nairobi by default
            zoom: 13,
        });
        map.addControl(new maplibregl.NavigationControl({ showCompass: false }), 'top-right');
        map.addControl(new maplibregl.ScaleControl({ unit: 'metric' }), 'bottom-right');
        // The offline module needs the instance to swap in a local style.
        window.__marcMap = map;

        map.on('load', () => {
            map.addSource(SOURCE_PLOTS, { type: 'geojson', data: emptyFC() });
            map.addLayer({
                id: 'plots-fill', type: 'fill', source: SOURCE_PLOTS,
                paint: { 'fill-color': '#1a3c2e', 'fill-opacity': 0.18 },
            });
            map.addLayer({
                id: 'plots-rgb-health', type: 'fill', source: SOURCE_PLOTS,
                filter: ['has', 'rgbVigor'],
                layout: { visibility: 'none' },
                paint: {
                    'fill-color': [
                        'interpolate', ['linear'], ['get', 'rgbVigor'],
                        -0.5, '#c0392b', 0.05, '#e3b341', 0.5, '#2f855a',
                    ],
                    'fill-opacity': 0.45,
                },
            });
            map.addLayer({
                id: 'plots-line', type: 'line', source: SOURCE_PLOTS,
                paint: { 'line-color': '#1a3c2e', 'line-width': 2 },
            });
            map.addLayer({
                id: 'plots-selected', type: 'line', source: SOURCE_PLOTS,
                filter: ['==', ['get', 'selected'], true],
                paint: { 'line-color': '#d4a017', 'line-width': 4 },
            });

            map.addSource(SOURCE_DRAFT, { type: 'geojson', data: emptyFC() });
            map.addLayer({
                id: 'draft-fill', type: 'fill', source: SOURCE_DRAFT,
                filter: ['==', '$type', 'Polygon'],
                paint: { 'fill-color': '#d4a017', 'fill-opacity': 0.25 },
            });
            map.addLayer({
                id: 'draft-line', type: 'line', source: SOURCE_DRAFT,
                filter: ['==', '$type', 'Polygon'],
                paint: { 'line-color': '#b8860b', 'line-width': 3 },
            });
            map.addLayer({
                id: 'draft-points', type: 'circle', source: SOURCE_DRAFT,
                filter: ['==', '$type', 'Point'],
                paint: {
                    'circle-radius': 6, 'circle-color': '#b8860b',
                    'circle-stroke-color': '#ffffff', 'circle-stroke-width': 2,
                },
            });

            map.on('click', onMapClick);
            map.on('dblclick', onMapDblClick);
        });
    }

    // --------------------------------------------------------------- drawing
    function onMapClick(e) {
        if (mode !== 'draw') return;
        draft.push({ lat: e.lngLat.lat, lng: e.lngLat.lng });
        renderDraft();
    }

    function onMapDblClick(e) {
        if (mode !== 'draw') return;
        e.preventDefault();
        if (draft.length >= 3) finishDrawing();
    }

    function renderDraft() {
        if (!map || !map.getSource(SOURCE_DRAFT)) return;
        const features = draft.map((p) => ({
            type: 'Feature', properties: {},
            geometry: { type: 'Point', coordinates: [p.lng, p.lat] },
        }));
        if (draft.length >= 3) {
            features.push({ type: 'Feature', properties: {}, geometry: Geo.toGeoJSON(draft) });
        }
        map.getSource(SOURCE_DRAFT).setData({ type: 'FeatureCollection', features });
        updateHud();
    }

    function updateHud() {
        const hasShape = draft.length >= 3;
        $('#hud-area').textContent = hasShape ? Geo.formatArea(draft) : '-';
        $('#hud-perimeter').textContent = hasShape
            ? (Geo.perimeterM(draft) / 1000).toFixed(2) + ' km' : '-';
        $('#hud-corners').textContent = String(draft.length);
        $('#save-btn').disabled = !(hasShape && selectedPlot);
    }

    function startDraw() {
        if (!selectedPlot) return setHint('Select or create a plot first');
        stopWalk();
        mode = 'draw';
        draft = [];
        renderDraft();
        setModeBadge('Drawing - tap corners');
        setHint('Tap each corner. Double-tap the last one to close the shape.');
    }

    function finishDrawing() {
        mode = 'idle';
        setModeBadge('Ready to save');
        setHint('Boundary drawn. Save it, or undo the last corner.');
        updateHud();
    }

    function cancelDrawing() {
        stopWalk();
        mode = 'idle';
        draft = [];
        renderDraft();
        setModeBadge('Viewing');
        setHint('');
    }

    function undoPoint() {
        if (!draft.length) return;
        draft.pop();
        renderDraft();
        if (mode === 'idle' && draft.length >= 3) mode = 'draw';
    }

    // ------------------------------------------------------------------ walk
    function startWalk() {
        if (!selectedPlot) return setHint('Select or create a plot first');
        if (!('geolocation' in navigator)) return setHint('This device has no GPS');

        stopWalk();
        mode = 'walk';
        draft = [];
        renderDraft();
        setModeBadge('Walking - recording your path');
        setHint('Walk the boundary. A point is added every few metres.');

        let last = null;
        watchId = navigator.geolocation.watchPosition(
            (pos) => {
                const p = { lat: pos.coords.latitude, lng: pos.coords.longitude };
                if (pos.coords.accuracy > 30) return;             // ignore poor fixes
                if (last && Geo.haversine(last, p) < 3) return;   // ignore jitter
                last = p;
                draft.push(p);
                renderDraft();
                map.jumpTo({ center: [p.lng, p.lat] });
            },
            () => setHint('Could not read GPS. Check location permission.'),
            { enableHighAccuracy: true, maximumAge: 2000, timeout: 15000 }
        );
    }

    function stopWalk() {
        if (watchId !== null) {
            navigator.geolocation.clearWatch(watchId);
            watchId = null;
        }
        if (mode === 'walk') {
            mode = 'idle';
            setModeBadge(draft.length >= 3 ? 'Ready to save' : 'Viewing');
        }
    }

    // ---------------------------------------------------------------- saving
    async function saveBoundary() {
        if (!selectedPlot || draft.length < 3) return;

        const btn = $('#save-btn');
        btn.disabled = true;
        btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Saving...';

        try {
            const out = await call(Api.setPlotGeometry(selectedPlot.id, {
                points: draft.map((p) => ({ lat: p.lat, lng: p.lng })),
            }));
            const summary = (out && out.summary) || {};
            const ha = summary.area_ha != null ? summary.area_ha : Geo.areaHa(draft);
            toastMsg('Boundary saved - ' + Number(ha).toFixed(2) + ' hectares', 'success');

            selectedPlot.geometry = Geo.toGeoJSON(draft);
            selectedPlot.area_ha = summary.area_ha;
            renderPlots();
            renderPlotsOnMap();
            cancelDrawing();
        } catch (err) {
            toastMsg(err.message || 'Could not save the boundary', 'error');
        } finally {
            btn.innerHTML = '<i class="fas fa-save"></i> Save boundary';
            btn.disabled = false;
            updateHud();
        }
    }

    // ----------------------------------------------------------------- plots
    async function loadFarms() {
        farms = (await call(Api.listFarms())) || [];
        const sel = $('#farm-select');
        sel.innerHTML = '';
        if (!farms.length) {
            sel.innerHTML = '<option value="">No farms yet</option>';
            $('#plot-list').innerHTML = '<div class="plot-item"><small>Create a farm first</small></div>';
            return;
        }
        farms.forEach((f) => {
            const opt = document.createElement('option');
            opt.value = f.id;
            opt.textContent = f.name;
            sel.appendChild(opt);
        });
        selectedFarmId = farms[0].id;
        await loadPlots();
    }

    async function loadPlots() {
        plots = (await call(Api.listPlots(selectedFarmId))) || [];
        try {
            const missions = (await call(Api.listDroneMissions({ farm_id: selectedFarmId }))) || [];
            const healthByPlot = new Map();
            missions.forEach((mission) => {
                const summary = mission.rgb_health;
                if (!mission.plot_id || !summary || !Number.isFinite(Number(summary.mean_vari))) return;
                const current = healthByPlot.get(String(mission.plot_id)) || [];
                current.push(Number(summary.mean_vari));
                healthByPlot.set(String(mission.plot_id), current);
            });
            plots.forEach((plot) => {
                const scores = healthByPlot.get(String(plot.id)) || [];
                plot.rgb_vigor = scores.length
                    ? scores.reduce((sum, score) => sum + score, 0) / scores.length
                    : null;
            });
        } catch (error) {
            console.warn('RGB plot overlay unavailable:', error);
            plots.forEach((plot) => { plot.rgb_vigor = null; });
        }
        selectedPlot = plots[0] || null;
        renderPlots();
        renderPlotsOnMap();
        fitPlots();

        if (selectedPlot && selectedPlot.geometry) {
            draft = Geo.fromGeoJSON(selectedPlot.geometry);
            renderDraft();
        } else {
            cancelDrawing();
        }
    }

    function renderPlots() {
        const list = $('#plot-list');
        list.innerHTML = '';
        if (!plots.length) {
            list.innerHTML = '<div class="plot-item"><small>No plots on this farm</small></div>';
            return;
        }
        plots.forEach((p) => {
            const el = document.createElement('div');
            el.className = 'plot-item' + (selectedPlot && p.id === selectedPlot.id ? ' active' : '');
            const area = p.area_ha != null ? Number(p.area_ha).toFixed(2) + ' ha'
                : (p.size_acres ? Number(p.size_acres).toFixed(2) + ' ac' : 'no boundary');
            const health = Number.isFinite(p.rgb_vigor)
                ? ` · RGB ${Number(p.rgb_vigor).toFixed(2)}` : '';
            el.innerHTML = '<span>' + p.name + '</span><small>' + area + health + '</small>';
            el.onclick = () => {
                selectedPlot = p;
                draft = p.geometry ? Geo.fromGeoJSON(p.geometry) : [];
                stopWalk();
                renderPlots();
                renderPlotsOnMap();
                renderDraft();
                if (draft.length >= 3) {
                    const c = Geo.centroid(draft);
                    map.jumpTo({ center: [c.lng, c.lat], zoom: Math.max(map.getZoom(), 15) });
                }
                setModeBadge('Viewing');
                setHint('');
            };
            list.appendChild(el);
        });
    }

    function renderPlotsOnMap() {
        if (!map || !map.getSource(SOURCE_PLOTS)) return;
        const features = plots.filter((p) => p.geometry).map((p) => ({
            type: 'Feature',
            properties: {
                id: p.id, name: p.name,
                selected: !!(selectedPlot && selectedPlot.id === p.id),
                ...(Number.isFinite(p.rgb_vigor) ? { rgbVigor: p.rgb_vigor } : {}),
            },
            geometry: p.geometry,
        }));
        map.getSource(SOURCE_PLOTS).setData({ type: 'FeatureCollection', features });
    }

    function fitPlots() {
        const withGeometry = plots.filter((p) => p.geometry);
        if (!withGeometry.length || !map) return;
        const bounds = new maplibregl.LngLatBounds();
        withGeometry.forEach((p) => {
            Geo.fromGeoJSON(p.geometry).forEach((pt) => bounds.extend([pt.lng, pt.lat]));
        });
        if (!bounds.isEmpty()) map.fitBounds(bounds, { padding: 60, maxZoom: 17 });
    }

    async function createPlot() {
        if (!selectedFarmId) return toastMsg('Select a farm first', 'error');
        const name = prompt('Name for the new plot', 'New plot');
        if (!name) return;
        try {
            await call(Api.createPlot(selectedFarmId, { name: name }));
            ToastRefreshAndDraw(name);
        } catch (err) {
            toastMsg(err.message || 'Could not create the plot', 'error');
        }
    }

    async function ToastRefreshAndDraw(name) {
        toastMsg('Plot created - now draw its boundary', 'success');
        await loadPlots();
        const created = plots.filter((p) => p.name === name)[0];
        if (created) {
            selectedPlot = created;
            renderPlots();
            renderPlotsOnMap();
            startDraw();
        }
    }

    // ------------------------------------------------------------------ misc
    function locate() {
        if (!('geolocation' in navigator)) return setHint('No GPS available');
        navigator.geolocation.getCurrentPosition(
            (pos) => map.flyTo({ center: [pos.coords.longitude, pos.coords.latitude], zoom: 16 }),
            () => setHint('Could not get your location'),
            { enableHighAccuracy: true, timeout: 15000 }
        );
    }

    // ------------------------------------------------------------------ boot
    function boot() {
        if (typeof maplibregl === 'undefined') {
            setHint('Map library failed to load - check the connection');
            return;
        }
        initMap();

        $('#farm-select').addEventListener('change', (e) => {
            selectedFarmId = Number(e.target.value);
            loadPlots().catch(() => setHint('Could not load plots'));
        });
        $('#draw-btn').addEventListener('click', startDraw);
        $('#walk-btn').addEventListener('click', startWalk);
        $('#undo-btn').addEventListener('click', undoPoint);
        $('#cancel-btn').addEventListener('click', cancelDrawing);
        $('#save-btn').addEventListener('click', saveBoundary);
        $('#new-plot-btn').addEventListener('click', createPlot);
        $('#locate-btn').addEventListener('click', locate);
        $('#fit-btn').addEventListener('click', fitPlots);
        $('#base-layer-select').addEventListener('change', (e) => setBaseLayer(e.target.value));
        $('#rgb-overlay-toggle').addEventListener('change', (e) => {
            rgbOverlayEnabled = e.target.checked;
            if (map && map.getLayer('plots-rgb-health')) {
                map.setLayoutProperty('plots-rgb-health', 'visibility',
                    rgbOverlayEnabled ? 'visible' : 'none');
            }
            $('#rgb-overlay-status').textContent = rgbOverlayEnabled
                ? 'RGB greenness estimate only; not NDVI or diagnosis.' : '';
        });
        const satellite = satelliteProvider();
        $('#satellite-date').textContent = satellite.date;
        $('#satellite-description').textContent = satellite.label;

        loadFarms().catch(() => setHint('Could not load farms'));
    }

    window.addEventListener('load', boot);
})();
