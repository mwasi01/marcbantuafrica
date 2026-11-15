#!/usr/bin/env python3
"""
Build an offline map pack (PMTiles) for one region and register it.

Run this on a machine with disk, bandwidth and the GIS tooling - not in a
Worker. It is a thin, readable wrapper around three commands that do the
real work, so the pipeline is obvious and reproducible.

Pipeline
--------
1. Download an OSM extract for the region (Geofabrik).
2. Cut the bounding box out of it with `osmium extract`.
3. Convert that extract to GeoJSON with `osmium export` (tippecanoe reads
   GeoJSON, not .osm.pbf - this step is mandatory).
4. Build vector tiles with `tippecanoe`.
5. Package them into a single `.pmtiles` file.
6. Upload to R2 and insert the row into map_packs.

Faster alternative: if a published PMTiles build exists (Protomaps), pass
`--source-url auto` and the first three steps are replaced by a single
`pmtiles extract` against that file.

Prerequisites (Linux/macOS; on Windows use WSL):
    tippecanoe      https://github.com/felt/tippecanoe
    pmtiles         go install github.com/protomaps/go-pmtiles@latest
    osmium-tool     apt install osmium-tool
    wrangler        npm i -g wrangler (logged in)

Usage
-----
    python tools/build_map_pack.py --region kiambu-ke \
        --name "Kiambu County" --pbf kenya-latest.osm.pbf \
        --bbox 36.55,-1.45,36.95,-1.05 --min-zoom 8 --max-zoom 14

The bounding box is min_lon,min_lat,max_lon,max_lat (GeoJSON order).
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path

WORK = Path("build/map_packs")
R2_BUCKET = "marcbantu-files"
DB_NAME = "marcbantu-db"


def run(cmd, **kwargs):
    print("  $", " ".join(str(c) for c in cmd))
    try:
        return subprocess.run([str(c) for c in cmd], check=True, **kwargs)
    except subprocess.CalledProcessError as exc:
        sys.exit(
            f"\n[FAIL] command failed with exit status {exc.returncode}.\n"
            f"        command: {' '.join(str(c) for c in cmd)}\n"
            "        Nothing was uploaded or registered."
        )


def find_latest_build(days: int = 45):
    """Return the newest Protomaps daily build URL that actually exists.

    The files are named YYYYMMDD.pmtiles and are not all published, so the
    only reliable way is to probe. HEAD requests keep this cheap.
    """
    import datetime
    import urllib.error
    import urllib.request

    today = datetime.date.today()
    print(f"  Looking for a published build in the last {days} days…")
    for i in range(days):
        day = (today - datetime.timedelta(days=i)).strftime("%Y%m%d")
        url = f"https://build.protomaps.com/{day}.pmtiles"
        try:
            req = urllib.request.Request(url, method="HEAD")
            with urllib.request.urlopen(req, timeout=20) as resp:
                if resp.status == 200:
                    print(f"  Found: {url}")
                    return url
        except urllib.error.HTTPError:
            continue
        except Exception:
            continue
    return None


def require(tool: str):
    if shutil.which(tool) is None:
        sys.exit(
            f"[FAIL] '{tool}' not found on PATH.\n"
            "Install it first (see the docstring), or run this inside WSL."
        )


def main():
    ap = argparse.ArgumentParser(description="Build and register an offline map pack")
    ap.add_argument("--region", required=True, help="slug, e.g. kiambu-ke")
    ap.add_argument("--name", required=True, help="human name, e.g. Kiambu County")
    ap.add_argument("--country", default="Kenya")
    ap.add_argument("--pbf", help="source .osm.pbf extract")
    ap.add_argument("--bbox", help="min_lon,min_lat,max_lon,max_lat")
    ap.add_argument("--min-zoom", type=int, default=8)
    ap.add_argument("--max-zoom", type=int, default=14)
    ap.add_argument("--version", default=None, help="defaults to YYYY-MM")
    ap.add_argument("--skip-build", action="store_true", help="only upload/register an existing .pmtiles")
    ap.add_argument(
        "--source-url",
        help="Extract from an existing PMTiles build. Use 'auto' to probe for the "
             "newest published Protomaps build. Needs only the `pmtiles` binary.",
    )
    args = ap.parse_args()

    WORK.mkdir(parents=True, exist_ok=True)
    pmtiles_path = WORK / f"{args.region}.pmtiles"
    version = args.version or __import__("datetime").date.today().strftime("%Y-%m")

    if args.source_url:
        # Fast path: cut the region straight out of a planet-scale PMTiles
        # file, so this is a few minutes instead of a full tile build.
        if not args.bbox:
            sys.exit("[FAIL] --bbox is required with --source-url")

        source = args.source_url
        if source == "auto":
            found = find_latest_build()
            if not found:
                sys.exit(
                    "[FAIL] No published build found in the last 45 days.\n"
                    "        Check https://maps.protomaps.com/builds/ for current files,\n"
                    "        or use the --pbf path with an OSM extract instead."
                )
            source = found

        require("pmtiles")
        print(f"[1/2] Extract {args.region} from {source}")
        run([
            "pmtiles", "extract", source, pmtiles_path,
            f"--bbox={args.bbox}", f"--maxzoom={args.max_zoom}",
        ])

    elif not args.skip_build:
        if not args.pbf:
            sys.exit("[FAIL] --pbf is required unless --skip-build is used")
        require("osmium")
        require("tippecanoe")
        require("pmtiles")

        extract = WORK / f"{args.region}.osm.pbf"
        print(f"[1/5] Extract {args.region} from {args.pbf}")
        if args.bbox:
            run(["osmium", "extract", "--overwrite", "--bbox", args.bbox, "-o", extract, args.pbf])
        else:
            shutil.copy(args.pbf, extract)

        # tippecanoe cannot read .osm.pbf: it consumes GeoJSON. osmium export
        # converts the extract, including the feature types tippecanoe needs.
        geojson = WORK / f"{args.region}.geojsonseq"
        print("[2/5] Export GeoJSON (osmium export)")
        run(["osmium", "export", "--overwrite", "-f", "geojsonseq", "-o", geojson, extract])

        mbtiles = WORK / f"{args.region}.mbtiles"
        print("[3/5] Tiles (tippecanoe)")
        # -zg picks a sensible max zoom; we cap it so packs stay downloadable
        # over a rural mobile connection.
        run([
            "tippecanoe", "-o", mbtiles,
            "-Z", args.min_zoom, "-z", args.max_zoom,
            "-l", "osm",
            "--drop-densest-as-needed",
            "--extend-zooms-if-still-dropping",
            "--force",
            "--name", args.name,
            geojson,
        ])

        print("[4/5] Package (pmtiles)")
        run(["pmtiles", "convert", mbtiles, pmtiles_path, "--force"])

    if not pmtiles_path.exists():
        sys.exit(f"[FAIL] {pmtiles_path} not found")

    size = pmtiles_path.stat().st_size
    print(f"[5/5] Upload {pmtiles_path.name} ({size / 1_048_576:.1f} MB) to R2")

    file_key = f"maps/{args.region}-{version}.pmtiles"
    run([
        "npx", "wrangler", "r2", "object", "put",
        f"{R2_BUCKET}/{file_key}",
        "--file", str(pmtiles_path),
        "--content-type", "application/vnd.pmtiles",
        "--remote",
    ])

    # Register the pack so /api/map/packs lists it.
    if args.bbox:
        min_lon, min_lat, max_lon, max_lat = [float(v) for v in args.bbox.split(",")]
    else:
        min_lat = min_lon = max_lat = max_lon = "NULL"

    sql = (
        "INSERT INTO map_packs "
        "(region_slug, name, country, min_lat, min_lon, max_lat, max_lon, "
        " min_zoom, max_zoom, size_bytes, file_key, version, active) VALUES "
        f"('{args.region}', '{args.name}', '{args.country}', "
        f"{min_lat}, {min_lon}, {max_lat}, {max_lon}, "
        f"{args.min_zoom}, {args.max_zoom}, {size}, '{file_key}', '{version}', 1);"
    )
    sql_path = WORK / f"register_{args.region}.sql"
    sql_path.write_text(sql, encoding="utf-8")

    run(["npx", "wrangler", "d1", "execute", DB_NAME, "--remote", "--file", str(sql_path)])

    print("\nDone.")
    print(f"  file_key : {file_key}")
    print(f"  size     : {size / 1_048_576:.1f} MB")
    print(f"  version  : {version}")
    print("\nSet FILES_PUBLIC_URL on the Worker so clients receive a download_url,")
    print("or serve the bucket through a custom domain in front of R2.")


if __name__ == "__main__":
    main()
