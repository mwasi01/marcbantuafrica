/**
 * Marcbantu Africa — browser geometry helpers.
 *
 * The JavaScript twin of backend/src/services/geo_service.py. The web map
 * needs area and perimeter while the farmer is still drawing, before
 * anything is sent to the server, so the maths has to exist on the client
 * too. Both implementations use the same formula (Chamberlain-Duquette
 * spherical excess), so the number on screen matches the number stored.
 *
 * Coordinates are {lat, lng} for ease of use with MapLibre and GPS.
 */
(function (global) {
    'use strict';

    const R = 6371008.8; // mean Earth radius, metres

    function toRad(d) { return (d * Math.PI) / 180; }

    function ring(points) {
        const pts = (points || []).map((p) => ({ lat: +p.lat, lng: +p.lng }));
        if (pts.length && (pts[0].lat !== pts[pts.length - 1].lat || pts[0].lng !== pts[pts.length - 1].lng)) {
            pts.push({ ...pts[0] });
        }
        return pts;
    }

    function haversine(a, b) {
        const dLat = toRad(b.lat - a.lat);
        const dLng = toRad(b.lng - a.lng);
        const s = Math.sin(dLat / 2) ** 2 +
            Math.cos(toRad(a.lat)) * Math.cos(toRad(b.lat)) * Math.sin(dLng / 2) ** 2;
        return 2 * R * Math.asin(Math.min(1, Math.sqrt(s)));
    }

    /** Geodesic area in m². Never a planar shoelace on degrees. */
    function areaM2(points) {
        const pts = ring(points);
        if (pts.length < 4) return 0;
        let total = 0;
        for (let i = 0; i < pts.length - 1; i++) {
            const lat1 = toRad(pts[i].lat);
            const lat2 = toRad(pts[i + 1].lat);
            const dLng = toRad(pts[i + 1].lng - pts[i].lng);
            total += dLng * (2 + Math.sin(lat1) + Math.sin(lat2));
        }
        return Math.abs((total * R * R) / 2);
    }

    function areaHa(points) { return areaM2(points) / 10000; }
    function areaAcres(points) { return areaM2(points) / 4046.8564224; }

    function perimeterM(points) {
        const pts = ring(points);
        let total = 0;
        for (let i = 0; i < pts.length - 1; i++) total += haversine(pts[i], pts[i + 1]);
        return total;
    }

    function centroid(points) {
        const pts = ring(points);
        if (pts.length < 4) {
            const n = pts.length || 1;
            return {
                lat: pts.reduce((s, p) => s + p.lat, 0) / n,
                lng: pts.reduce((s, p) => s + p.lng, 0) / n,
            };
        }
        const lat0 = pts.reduce((s, p) => s + p.lat, 0) / pts.length;
        const lng0 = pts.reduce((s, p) => s + p.lng, 0) / pts.length;
        const kx = Math.cos(toRad(lat0)) || 1e-9;
        let twiceArea = 0, cx = 0, cy = 0;
        for (let i = 0; i < pts.length - 1; i++) {
            const x0 = (pts[i].lng - lng0) * kx, y0 = pts[i].lat - lat0;
            const x1 = (pts[i + 1].lng - lng0) * kx, y1 = pts[i + 1].lat - lat0;
            const cross = x0 * y1 - x1 * y0;
            twiceArea += cross;
            cx += (x0 + x1) * cross;
            cy += (y0 + y1) * cross;
        }
        if (Math.abs(twiceArea) < 1e-12) return { lat: lat0, lng: lng0 };
        cx /= 3 * twiceArea;
        cy /= 3 * twiceArea;
        return { lat: lat0 + cy, lng: lng0 + cx / kx };
    }

    function bbox(points) {
        const pts = ring(points);
        if (!pts.length) return null;
        return {
            minLat: Math.min(...pts.map((p) => p.lat)),
            minLng: Math.min(...pts.map((p) => p.lng)),
            maxLat: Math.max(...pts.map((p) => p.lat)),
            maxLng: Math.max(...pts.map((p) => p.lng)),
        };
    }

    function pointInPolygon(pt, points) {
        const pts = ring(points);
        if (pts.length < 4) return false;
        let inside = false;
        for (let i = 0, j = pts.length - 2; i < pts.length - 1; j = i++) {
            const yi = pts[i].lat, xi = pts[i].lng;
            const yj = pts[j].lat, xj = pts[j].lng;
            if ((yi > pt.lat) !== (yj > pt.lat) &&
                pt.lng < ((xj - xi) * (pt.lat - yi)) / (yj - yi) + xi) {
                inside = !inside;
            }
        }
        return inside;
    }

    /** GeoJSON Polygon for MapLibre (lon, lat order). */
    function toGeoJSON(points) {
        const pts = ring(points);
        return {
            type: 'Polygon',
            coordinates: [pts.map((p) => [p.lng, p.lat])],
        };
    }

    function fromGeoJSON(geometry) {
        if (!geometry || geometry.type !== 'Polygon' || !geometry.coordinates) return [];
        return geometry.coordinates[0].map((c) => ({ lat: c[1], lng: c[0] }));
    }

    function formatArea(points) {
        const ha = areaHa(points);
        if (ha >= 1) return ha.toFixed(2) + ' ha';
        if (ha > 0) return (ha * 10000).toFixed(0) + ' m²';
        return '—';
    }

    global.Geo = {
        areaM2, areaHa, areaAcres, perimeterM, centroid, bbox,
        pointInPolygon, toGeoJSON, fromGeoJSON, haversine, formatArea,
    };
})(window);
