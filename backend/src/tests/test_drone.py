"""Tests for drone mission ownership and photo readiness."""
import json

import pytest

from routes import drone
from tests import make_request


class MissionDB:
    def __init__(self):
        self.farms = [{"id": 3, "farmer_id": 7, "name": "North Farm"}]
        self.plots = []
        self.missions = []
        self.assets = []
        self.uploads = []
        self.next_id = 1

    async def query_one(self, sql, params):
        if "FROM farms WHERE id" in sql:
            return next((f for f in self.farms
                         if f["id"] == params[0] and f["farmer_id"] == params[1]), None)
        if "FROM plots p" in sql:
            return next((p for p in self.plots
                         if p["id"] == params[0] and p["farm_id"] == params[1]), None)
        if "FROM drone_missions m" in sql:
            mission = next((m for m in self.missions
                            if m["id"] == params[0] and m["owner_id"] == params[1]), None)
            if mission:
                farm = next(f for f in self.farms if f["id"] == mission["farm_id"])
                plot = next((p for p in self.plots if p["id"] == mission.get("plot_id")), None)
                return {**mission, "farm_name": farm["name"],
                        "plot_name": plot["name"] if plot else None}
            return None
        if "FROM uploads" in sql:
            return next((u for u in self.uploads
                         if u["id"] == params[0] and u["farmer_id"] == params[1]), None)
        if "SELECT id FROM drone_assets" in sql:
            return next((a for a in self.assets
                         if a["mission_id"] == params[0] and a["file_key"] == params[1]), None)
        if "COUNT(*) AS n FROM drone_assets" in sql:
            count = sum(1 for a in self.assets
                        if a["mission_id"] == params[0] and a["kind"] == params[1])
            return {"n": count}
        return None

    async def query(self, sql, params):
        if "FROM drone_assets" in sql:
            return [a.copy() for a in self.assets if a["mission_id"] == params[0]]
        return []

    async def insert(self, table, values):
        row = dict(values)
        row["id"] = self.next_id
        self.next_id += 1
        rows = {"drone_missions": self.missions, "drone_assets": self.assets}[table]
        rows.append(row)
        return row["id"]

    async def update(self, table, values, where, params):
        rows = {"drone_missions": self.missions, "drone_assets": self.assets}[table]
        row = next(item for item in rows if item["id"] == params[0])
        row.update(values)


def _wire(monkeypatch, db, body):
    def auth(_request, _env):
        return {"id": 7}, None

    async def parse(_request):
        return body

    monkeypatch.setattr(drone, "DB", lambda _env: db)
    monkeypatch.setattr(drone, "require_auth", auth)
    monkeypatch.setattr(drone, "parse_json", parse)


@pytest.mark.asyncio
async def test_create_mission_is_scoped_to_owned_farm(monkeypatch):
    db = MissionDB()
    _wire(monkeypatch, db, {"farm_id": 3, "name": "Maize survey", "altitude_m": 60})

    response = await drone.create_mission(
        make_request("POST", "http://localhost/api/drone/missions"), object()
    )

    assert response.status == 201
    mission = json.loads(response.body)["data"]
    assert mission["status"] == "uploading"
    assert mission["farm_id"] == 3
    assert 1.5 < mission["gsd_cm"] < 1.8


@pytest.mark.asyncio
async def test_create_mission_rejects_another_farmers_farm(monkeypatch):
    db = MissionDB()
    db.farms[0]["farmer_id"] = 9
    _wire(monkeypatch, db, {"farm_id": 3, "name": "Private farm"})

    response = await drone.create_mission(
        make_request("POST", "http://localhost/api/drone/missions"), object()
    )

    assert response.status == 404
    assert db.missions == []


@pytest.mark.asyncio
async def test_create_mission_rejects_invalid_altitude(monkeypatch):
    db = MissionDB()
    _wire(monkeypatch, db, {
        "farm_id": 3, "name": "Bad altitude", "altitude_m": "high",
    })

    response = await drone.create_mission(
        make_request("POST", "http://localhost/api/drone/missions"), object()
    )

    assert response.status == 400
    assert db.missions == []


@pytest.mark.asyncio
async def test_foreign_upload_cannot_be_attached(monkeypatch):
    db = MissionDB()
    db.missions.append({
        "id": 2, "owner_id": 7, "farm_id": 3, "plot_id": None,
        "name": "Survey", "status": "uploading", "photo_count": 0,
    })
    db.uploads.append({
        "id": 8, "farmer_id": 9, "file_key": "uploads/9/private.jpg",
        "file_size": 10, "mime_type": "image/jpeg",
    })
    _wire(monkeypatch, db, {"upload_id": 8, "kind": "photo"})

    response = await drone.add_asset(
        make_request("POST", "http://localhost/api/drone/missions/2/assets"),
        object(), 2,
    )

    assert response.status == 404
    assert db.assets == []


@pytest.mark.asyncio
async def test_photo_threshold_marks_mission_ready(monkeypatch):
    db = MissionDB()
    db.missions.append({
        "id": 2, "owner_id": 7, "farm_id": 3, "plot_id": None,
        "name": "Survey", "status": "uploading", "photo_count": 11,
        "overlap_pct": 75,
    })
    db.uploads.append({
        "id": 8, "farmer_id": 7, "farm_id": 3, "file_key": "uploads/7/photo.jpg",
        "file_size": 10, "mime_type": "image/jpeg",
    })
    db.assets.extend({
        "id": i, "mission_id": 2, "kind": "photo",
        "file_key": f"uploads/7/{i}.jpg", "file_size": 10, "mime": "image/jpeg",
    } for i in range(1, 12))
    _wire(monkeypatch, db, {"upload_id": 8, "kind": "photo"})

    response = await drone.add_asset(
        make_request("POST", "http://localhost/api/drone/missions/2/assets"),
        object(), 2,
    )

    assert response.status == 201
    mission = json.loads(response.body)["data"]
    assert mission["status"] == "ready"
    assert mission["photo_count"] == 12
