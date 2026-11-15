/**
 * Marcbantu Africa - offline map packs.
 *
 * Downloads a PMTiles pack once, keeps it in Cache Storage, and renders it
 * through MapLibre's pmtiles:// protocol. After that the map draws with no
 * connection at all: the tile data is local, and the geometry lives in the
 * file rather than in a tile server.
 *
 * Flow:
 *   1. Ask the API which packs exist and which one covers the farmer.
 *   2. Download the pack (authenticated, ranged, from the Worker).
 *   3. Store the bytes in Cache Storage.
 *   4. Register a PMTiles source over the cached bytes.
 *   5. Add vector layers for water, landuse, buildings, roads and places.
 */
import { PMTiles, Protocol } from 'https://unpkg.com/pmtiles@3/+esm';

const CACHE_NAME = 'marcbantu-map-packs';
const SOURCE_ID = 'offline-basemap';

let protocol = null;
let registered = null;

function token() {
    return localStorage.getItem('marcbantu_token') || '';
}

function cacheKey(packId) {
    return `/__map_pack/${packId}`;
}

/** Which packs exist, and which one covers a point. */
async function listPacks(lat, lon) {
    const params = {};
    if (lat != null && lon != null) { params.lat = lat; params.lon = lon; }
    const res = await window.Api.listMapPacks(params);
    if (!res.ok) throw new Error(res.error || 'Could not list map packs');
    return res.data || { packs: [] };
}

async function isDownloaded(packId) {
    const cache = await caches.open(CACHE_NAME);
    return !!(await cache.match(cacheKey(packId)));
}

/** Download a pack, reporting 0..1 progress. */
async function downloadPack(pack, onProgress) {
    const url = window.Api.packFileUrl(pack.id);
    const res = await fetch(url, {
        headers: { Authorization: `Bearer ${token()}` },
    });
    if (!res.ok) {
        throw new Error(`Download failed (HTTP ${res.status})`);
    }

    const total = Number(res.headers.get('Content-Length')) || pack.size_bytes || 0;
    const reader = res.body.getReader();
    const chunks = [];
    let received = 0;

    for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        chunks.push(value);
        received += value.length;
        if (onProgress) onProgress(total ? received / total : 0);
    }

    const blob = new Blob(chunks, { type: 'application/vnd.pmtiles' });
    const cache = await caches.open(CACHE_NAME);
    await cache.put(cacheKey(pack.id), new Response(blob, {
        headers: {
            'Content-Type': 'application/vnd.pmtiles',
            'X-Pack-Name': pack.name || '',
        },
    }));
    return blob.size;
}

/** The style that makes a tippecanoe "osm" layer look like a map. */
function offlineStyle(key) {
    const src = SOURCE_ID;
    return {
        version: 8,
        sources: {
            [src]: { type: 'vector', url: `pmtiles://${key}` },
        },
        layers: [
            { id: 'bg', type: 'background', paint: { 'background-color': '#f4f1ea' } },
            {
                id: 'water', type: 'fill', source: src, 'source-layer': 'osm',
                filter: ['any', ['==', ['get', 'natural'], 'water'], ['==', ['get', 'waterway'], 'riverbank']],
                paint: { 'fill-color': '#a8c8e0' },
            },
            {
                id: 'landuse', type: 'fill', source: src, 'source-layer': 'osm',
                filter: ['has', 'landuse'],
                paint: { 'fill-color': '#e4ead9', 'fill-opacity': 0.7 },
            },
            {
                id: 'buildings', type: 'fill', source: src, 'source-layer': 'osm',
                filter: ['has', 'building'],
                paint: { 'fill-color': '#d9d2c6', 'fill-outline-color': '#c4bbad' },
            },
            {
                id: 'roads-casing', type: 'line', source: src, 'source-layer': 'osm',
                filter: ['has', 'highway'],
                paint: {
                    'line-color': '#c9bda6',
                    'line-width': ['interpolate', ['linear'], ['zoom'], 10, 1, 16, 6],
                },
            },
            {
                id: 'roads', type: 'line', source: src, 'source-layer': 'osm',
                filter: ['has', 'highway'],
                paint: {
                    'line-color': '#ffffff',
                    'line-width': ['interpolate', ['linear'], ['zoom'], 10, 0.5, 16, 4],
                },
            },
            {
                id: 'places', type: 'symbol', source: src, 'source-layer': 'osm',
                filter: ['has', 'name'],
                layout: {
                    'text-field': ['get', 'name'],
                    'text-size': ['interpolate', ['linear'], ['zoom'], 10, 10, 16, 13],
                    'text-font': ['Noto Sans Regular'],
                },
                paint: { 'text-color': '#333', 'text-halo-color': '#fff', 'text-halo-width': 1 },
            },
        ],
    };
}

/** Build a PMTiles instance backed by the cached bytes. */
async function openCachedPack(packId) {
    const cache = await caches.open(CACHE_NAME);
    const resp = await cache.match(cacheKey(packId));
    if (!resp) throw new Error('Pack is not downloaded');

    const buffer = await resp.arrayBuffer();
    const key = `pack-${packId}`;

    const source = {
        getKey: () => key,
        getBytes: async (offset, length) => {
            const start = offset;
            const end = Math.min(offset + length, buffer.byteLength);
            return new Uint8Array(buffer.slice(start, end));
        },
    };

    if (!protocol) {
        protocol = new Protocol();
        maplibregl.addProtocol('pmtiles', protocol.tile);
    }
    const instance = new PMTiles(source);
    protocol.add(instance);
    registered = key;
    return key;
}

/** Draw the cached pack on the map (replacing the online raster base). */
async function activate(packId) {
    const map = window.__marcMap;
    if (!map) throw new Error('Map is not ready');

    const key = await openCachedPack(packId);
    const style = offlineStyle(key);

    map.setStyle(style, { diff: false });
    return key;
}

function applyUI(status, progress) {
    const el = document.getElementById('offline-status');
    if (!el) return;
    if (status) el.textContent = status;
    if (progress != null) {
        el.textContent = `Downloading map ... ${Math.round(progress * 100)}%`;
    }
}

/** Entry point used by the toolbar button. */
async function start() {
    const map = window.__marcMap;
    if (!map) return;

    const btn = document.getElementById('offline-btn');
    if (btn) btn.disabled = true;

    try {
        const center = map.getCenter();
        const data = await listPacks(center.lat, center.lng);
        const packs = data.packs || [];

        if (!packs.length) {
            applyUI('No offline packs available for this area yet');
            return;
        }

        const covering = packs.filter((p) => p.covers_point)[0] || packs[0];

        if (await isDownloaded(covering.id)) {
            applyUI(`Using offline map: ${covering.name}`);
            await activate(covering.id);
            return;
        }

        const ok = confirm(
            `Download "${covering.name}" for offline use?\n\n` +
            `${covering.size_mb} MB, one time. The map then works with no signal.`
        );
        if (!ok) return;

        applyUI('Starting download...', 0);
        await downloadPack(covering, (p) => applyUI(null, p));
        applyUI(`Offline map ready: ${covering.name}`);
        await activate(covering.id);
        if (window.Toast) window.Toast.show('Offline map downloaded', 'success');
    } catch (err) {
        console.error('[offline-map]', err);
        applyUI(err.message || 'Offline map failed');
        if (window.Toast) window.Toast.show(err.message || 'Offline map failed', 'error');
    } finally {
        if (btn) btn.disabled = false;
    }
}

window.MarcOffline = { start, activate, downloadPack, listPacks, isDownloaded };

document.addEventListener('DOMContentLoaded', () => {
    const btn = document.getElementById('offline-btn');
    if (btn) btn.addEventListener('click', () => { start(); });
});
