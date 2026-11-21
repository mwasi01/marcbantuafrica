"""Tests for the tractor simulation-only control boundary."""
import json

import pytest

from routes import machinery
from tests import make_request


class MachineDB:
    def __init__(self):
        self.machine = {"id": 4, "owner_id": 7, "name": "Test tractor"}
        self.events = []

    async def query_one(self, sql, params):
        if "FROM machinery WHERE id" in sql:
            return self.machine if params == [4, 7] else None
        if "COUNT(*) AS n FROM tractor_control_events" in sql:
            return {"n": len(self.events)}
        return None

    async def insert(self, table, values):
        assert table == "tractor_control_events"
        row = dict(values, id=len(self.events) + 1)
        self.events.append(row)
        return row["id"]


def _wire(monkeypatch, db, body):
    monkeypatch.setattr(machinery, "DB", lambda _env: db)
    monkeypatch.setattr(machinery, "require_auth", lambda _request, _env: ({"id": 7}, None))

    async def parse(_request):
        return body

    monkeypatch.setattr(machinery, "parse_json", parse)


@pytest.mark.asyncio
async def test_live_tractor_control_is_rejected(monkeypatch):
    db = MachineDB()
    _wire(monkeypatch, db, {
        "mode": "live",
        "command": "stop",
        "confirmation": "SIMULATE",
    })

    response = await machinery.simulate_control(
        make_request("POST", "http://localhost/api/machinery/4/controls"),
        object(), 4,
    )

    assert response.status == 403
    assert db.events == []


@pytest.mark.asyncio
async def test_tractor_simulation_is_audited_without_hardware_dispatch(monkeypatch):
    db = MachineDB()
    _wire(monkeypatch, db, {
        "mode": "simulation",
        "command": "emergency_stop",
        "confirmation": "SIMULATE",
    })

    response = await machinery.simulate_control(
        make_request("POST", "http://localhost/api/machinery/4/controls"),
        object(), 4,
    )

    data = json.loads(response.body)["data"]
    assert response.status == 201
    assert data["simulated"] is True
    assert data["hardware_dispatched"] is False
    assert db.events[0]["command"] == "emergency_stop"
