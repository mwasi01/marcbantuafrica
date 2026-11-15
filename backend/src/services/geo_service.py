"""
Marcbantu Africa — geospatial geometry engine.

Pure standard library so it runs unchanged inside a Cloudflare Worker
(Pyodide), in a container, or in a test process. This is the "QGIS maths"
that a farm actually needs: geodesic area, perimeter, centroid, point
containment, bounding boxes and line simplification.

Design notes
------------
* Coordinates are (lat, lon) in WGS84 degrees, the order GPS returns and the
  order Android/MapLibre hand us.
* Area uses the Chamberlain-Duquette spherical excess formula, not a planar
  shoelace on degrees. A shoelace on degrees overstates area by ~1/cos(lat)^2
  (roughly 65% too much at 50 degrees north) and would make every farm's
  hectare figure wrong.
* Point-in-polygon uses ray casting in the lon/lat plane. Over a farm-sized
  polygon (a few kilometres) the distortion is negligible; for continental
  shapes you would project first.
* Nothing here allocates heavily: these run per request.
"""

import json
import math

EARTH_RADIUS_M = 6371008.8  # IUGG mean radius


# --------------------------------------------------------------------- units
def clamp_lat(lat: float) -> float:
    return max(-90.0, min(90.0, lat))


def wrap_lon(lon: float) -> float:
    while lon > 180.0:
        lon -= 360.0
    while lon < -180.0:
        lon += 360.0
    return lon


def haversine_m(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Great-circle distance in metres between two WGS84 points."""
    p1 = math.radians(clamp_lat(lat1))
    p2 = math.radians(clamp_lat(lat2))
    dp = p2 - p1
    dl = math.radians(wrap_lon(lon2 - lon1))
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * EARTH_RADIUS_M * math.asin(min(1.0, math.sqrt(a)))


# --------------------------------------------------------------------- rings
def _as_ring(coords):
    """Normalise a coordinate list into a closed ring of (lat, lon) tuples."""
    ring = [(float(c[0]), float(c[1])) for c in coords]
    if ring and ring[0] != ring[-1]:
        ring.append(ring[0])
    return ring


def validate_polygon(coords):
    """Return a list of human-readable problems; empty means usable."""
    problems = []
    try:
        ring = _as_ring(coords)
    except (TypeError, ValueError, IndexError):
        return ["Coordinates must be a list of [latitude, longitude] pairs"]

    if len(ring) < 4:
        problems.append("A plot needs at least three corners")
        return problems
    for lat, lon in ring:
        if not (-90.0 <= lat <= 90.0):
            problems.append(f"Latitude {lat} is outside -90..90")
            break
    for lat, lon in ring:
        if not (-180.0 <= lon <= 180.0):
            problems.append(f"Longitude {lon} is outside -180..180")
            break
    if not problems and _self_intersects(ring):
        problems.append("The boundary crosses itself; redraw the plot")
    if not problems and polygon_area_m2(ring) <= 1.0:
        problems.append("The plot encloses no measurable area")
    return problems


def polygon_area_m2(coords) -> float:
    """Geodesic area of a polygon in square metres (Chamberlain-Duquette)."""
    ring = _as_ring(coords)
    if len(ring) < 4:
        return 0.0
    total = 0.0
    n = len(ring) - 1  # ring is closed; the last point repeats the first
    for i in range(n):
        lat1 = math.radians(ring[i][0])
        lon1 = math.radians(ring[i][1])
        lat2 = math.radians(ring[i + 1][0])
        lon2 = math.radians(ring[i + 1][1])
        total += (lon2 - lon1) * (2 + math.sin(lat1) + math.sin(lat2))
    return abs(total * EARTH_RADIUS_M * EARTH_RADIUS_M / 2.0)


def polygon_area_ha(coords) -> float:
    return round(polygon_area_m2(coords) / 10_000.0, 4)


def polygon_area_acres(coords) -> float:
    return round(polygon_area_m2(coords) / 4046.8564224, 4)


def perimeter_m(coords) -> float:
    ring = _as_ring(coords)
    if len(ring) < 2:
        return 0.0
    total = 0.0
    for i in range(len(ring) - 1):
        total += haversine_m(ring[i][0], ring[i][1], ring[i + 1][0], ring[i + 1][1])
    return total


def line_length_m(coords) -> float:
    """Length of an open path, e.g. a walked boundary or a track."""
    pts = [(float(c[0]), float(c[1])) for c in coords]
    if len(pts) < 2:
        return 0.0
    total = 0.0
    for i in range(len(pts) - 1):
        total += haversine_m(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1])
    return total


# ------------------------------------------------------------------ centroid
def centroid(coords):
    """Area-weighted centroid, computed in a local equirectangular frame."""
    ring = _as_ring(coords)
    if len(ring) < 4:
        pts = ring or [(0.0, 0.0)]
        return (sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts))

    lat0 = sum(p[0] for p in ring) / len(ring)
    lon0 = sum(p[1] for p in ring) / len(ring)
    kx = math.cos(math.radians(lat0)) or 1e-9

    pts = [((p[1] - lon0) * kx, p[0] - lat0) for p in ring]
    twice_area = 0.0
    cx = 0.0
    cy = 0.0
    for i in range(len(pts) - 1):
        x0, y0 = pts[i]
        x1, y1 = pts[i + 1]
        cross = x0 * y1 - x1 * y0
        twice_area += cross
        cx += (x0 + x1) * cross
        cy += (y0 + y1) * cross

    if abs(twice_area) < 1e-12:
        return (lat0, lon0)
    cx /= 3.0 * twice_area
    cy /= 3.0 * twice_area
    return (lat0 + cy, lon0 + cx / kx)


# ------------------------------------------------------------ containment
def point_in_polygon(lat: float, lon: float, coords) -> bool:
    """Ray casting; boundary points count as inside."""
    ring = _as_ring(coords)
    if len(ring) < 4:
        return False
    inside = False
    n = len(ring) - 1
    for i in range(n):
        y1, x1 = ring[i]
        y2, x2 = ring[i + 1]
        if _on_segment(lat, lon, y1, x1, y2, x2):
            return True
        if (y1 > lat) != (y2 > lat):
            t = (lat - y1) / (y2 - y1)
            if lon < x1 + t * (x2 - x1):
                inside = not inside
    return inside


def _on_segment(lat, lon, y1, x1, y2, x2, tol=1e-9) -> bool:
    cross = (lon - x1) * (y2 - y1) - (lat - y1) * (x2 - x1)
    if abs(cross) > tol:
        return False
    return (
        min(x1, x2) - tol <= lon <= max(x1, x2) + tol
        and min(y1, y2) - tol <= lat <= max(y1, y2) + tol
    )


def _self_intersects(ring, limit=200) -> bool:
    """True when two non-adjacent edges cross. Capped for very long rings."""
    pts = ring[:-1]
    n = len(pts)
    if n > limit:
        return False
    for i in range(n):
        a1 = pts[i]
        a2 = pts[(i + 1) % n]
        for j in range(i + 1, n):
            if j == i or (j + 1) % n == i or (i + 1) % n == j:
                continue
            b1 = pts[j]
            b2 = pts[(j + 1) % n]
            if _segments_cross(a1, a2, b1, b2):
                return True
    return False


def _orient(p, q, r):
    return (q[1] - p[1]) * (r[0] - p[0]) - (q[0] - p[0]) * (r[1] - p[1])


def _segments_cross(a1, a2, b1, b2) -> bool:
    d1 = _orient(a1, a2, b1)
    d2 = _orient(a1, a2, b2)
    d3 = _orient(b1, b2, a1)
    d4 = _orient(b1, b2, a2)
    return ((d1 > 0) != (d2 > 0)) and ((d3 > 0) != (d4 > 0))


# ------------------------------------------------------------------ bounding
def bbox(coords):
    """(min_lat, min_lon, max_lat, max_lon) — the cheap SQL filter."""
    ring = _as_ring(coords)
    if not ring:
        return None
    lats = [p[0] for p in ring]
    lons = [p[1] for p in ring]
    return (min(lats), min(lons), max(lats), max(lons))


def bbox_contains(bb, lat, lon) -> bool:
    if not bb:
        return False
    min_lat, min_lon, max_lat, max_lon = bb
    return min_lat <= lat <= max_lat and min_lon <= lon <= max_lon


# ---------------------------------------------------------------- simplify
def simplify(coords, tolerance_m: float):
    """Douglas-Peucker, with distances measured in metres.

    A walked boundary can carry hundreds of noisy GPS fixes; this keeps the
    shape while cutting storage and drawing cost. Tolerance is the maximum
    deviation, so 3 m is imperceptible at field scale.
    """
    pts = [(float(c[0]), float(c[1])) for c in coords]
    if len(pts) <= 2 or tolerance_m <= 0:
        return pts

    was_closed = pts[0] == pts[-1]
    lat0 = sum(p[0] for p in pts) / len(pts)
    kx = math.cos(math.radians(lat0)) or 1e-9

    def to_xy(p):
        return (p[1] * kx, p[0])

    def perp_dist(p, a, b):
        px, py = to_xy(p)
        ax, ay = to_xy(a)
        bx, by = to_xy(b)
        dx, dy = bx - ax, by - ay
        if dx == 0 and dy == 0:
            return math.hypot(px - ax, py - ay) * 111_320.0
        t = ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)
        t = max(0.0, min(1.0, t))
        cx, cy = ax + t * dx, ay + t * dy
        return math.hypot(px - cx, py - cy) * 111_320.0

    keep = [False] * len(pts)
    keep[0] = keep[-1] = True
    stack = [(0, len(pts) - 1)]
    while stack:
        start, end = stack.pop()
        worst = 0.0
        index = -1
        for i in range(start + 1, end):
            d = perp_dist(pts[i], pts[start], pts[end])
            if d > worst:
                worst = d
                index = i
        if worst > tolerance_m and index > 0:
            keep[index] = True
            stack.append((start, index))
            stack.append((index, end))

    out = [pts[i] for i in range(len(pts)) if keep[i]]
    if was_closed and out[0] != out[-1]:
        out.append(out[0])
    return out


# -------------------------------------------------------------- GeoJSON glue
def to_geojson_polygon(coords):
    """Minimal GeoJSON for storage and for MapLibre."""
    ring = _as_ring(coords)
    return {
        "type": "Polygon",
        "coordinates": [[[lon, lat] for lat, lon in ring]],
    }


def from_geojson(geometry):
    """Extract the outer ring of a GeoJSON Polygon as (lat, lon) pairs."""
    if not geometry or geometry.get("type") != "Polygon":
        return []
    rings = geometry.get("coordinates") or []
    if not rings:
        return []
    return [(pt[1], pt[0]) for pt in rings[0]]


def summarise(coords) -> dict:
    """Everything a plot needs, in one call."""
    ring = _as_ring(coords)
    lat, lon = centroid(ring)
    bb = bbox(ring)
    return {
        "area_m2": round(polygon_area_m2(ring), 1),
        "area_ha": polygon_area_ha(ring),
        "area_acres": polygon_area_acres(ring),
        "perimeter_m": round(perimeter_m(ring), 1),
        "centroid": {"lat": round(lat, 7), "lon": round(lon, 7)},
        "bbox": {
            "min_lat": bb[0], "min_lon": bb[1], "max_lat": bb[2], "max_lon": bb[3]
        } if bb else None,
        "corners": len(ring) - 1,
    }


# ------------------------------------------------------------ D1 persistence
def prepare_geometry(coords):
    """Validate a boundary and produce the columns `plots` stores.

    Returns (columns, problems). `columns` maps 1:1 onto the columns added by
    migration 022; `problems` is a list of human-readable reasons the boundary
    is unusable (empty list means valid).
    """
    problems = validate_polygon(coords)
    if problems:
        return None, problems

    ring = _as_ring(coords)
    info = summarise(ring)
    bb = info["bbox"]

    columns = {
        "geometry_json": json.dumps(to_geojson_polygon(ring), separators=(",", ":")),
        "bbox_min_lat": round(bb["min_lat"], 7),
        "bbox_min_lon": round(bb["min_lon"], 7),
        "bbox_max_lat": round(bb["max_lat"], 7),
        "bbox_max_lon": round(bb["max_lon"], 7),
        "area_ha": info["area_ha"],
        "perimeter_m": info["perimeter_m"],
        "centroid_lat": info["centroid"]["lat"],
        "centroid_lon": info["centroid"]["lon"],
    }
    return columns, []


def coords_from_payload(data):
    """Accept the three boundary shapes clients actually send.

    1. {"geometry": {"type": "Polygon", "coordinates": [[[lon, lat], ...]]}}
    2. {"coordinates": [[lat, lon], ...]}
    3. {"points": [{"lat": .., "lng": ..}, ...]}   (Android / GPS walk)
    """
    if not data:
        return [], "Send a boundary"

    geom = data.get("geometry")
    if isinstance(geom, dict):
        ring = from_geojson(geom)
        if ring:
            return ring, None
        return [], "geometry must be a GeoJSON Polygon"

    raw = data.get("coordinates") or data.get("points") or data.get("boundary")
    if not raw:
        return [], "Send geometry, coordinates or points"

    out = []
    for item in raw:
        if isinstance(item, dict):
            lat = item.get("lat", item.get("latitude"))
            lon = item.get("lng", item.get("lon", item.get("longitude")))
        elif isinstance(item, (list, tuple)) and len(item) >= 2:
            lat, lon = item[0], item[1]
        else:
            return [], "Each point needs a latitude and a longitude"
        try:
            out.append((float(lat), float(lon)))
        except (TypeError, ValueError):
            return [], "Each point needs numeric latitude and longitude"
    return out, None
