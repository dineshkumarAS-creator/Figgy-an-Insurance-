"""
Radar zone computation: verdict, zone statuses, compass geometry,
sorting, and alert card generation.
"""

from __future__ import annotations

import math
import uuid
from datetime import datetime, timezone, timedelta
from typing import Any

from app.config.thresholds import get_triggered_thresholds
from app.utils.weather_client import get_zone_conditions

# ---------------------------------------------------------------------------
# Radar zones (Chennai) — letter ids for API; each maps to a weather hub
# ---------------------------------------------------------------------------

RADAR_ZONES: dict[str, dict[str, Any]] = {
    "A": {
        "name": "T Nagar",
        "lat": 13.0827,
        "lng": 80.2707,
        "weather_zone": "Central",
    },
    "B": {
        "name": "Nungambakkam",
        "lat": 13.0780,
        "lng": 80.2420,
        "weather_zone": "Central",
    },
    "C": {
        "name": "Adyar",
        "lat": 13.0067,
        "lng": 80.2206,
        "weather_zone": "East",
    },
    "D": {
        "name": "Velachery",
        "lat": 12.9815,
        "lng": 80.2181,
        "weather_zone": "South",
    },
}

_STATUS_ORDER = {"best": 0, "safe": 1, "caution": 2, "avoid": 3}

_NEARBY_KM = 6.0
_SAFE_RING_KM = 4.0
_CAUTION_RING_MAX_KM = 7.0


def haversine_km(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Great-circle distance in km."""
    r = 6371.0
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlmb = math.radians(lng2 - lng1)
    a = math.sin(dphi / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dlmb / 2) ** 2
    return 2 * r * math.asin(math.sqrt(a))


def bearing_deg(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    """Bearing from point 1 to point 2, 0° = North, clockwise."""
    phi1, phi2 = math.radians(lat1), math.radians(lat2)
    dlmb = math.radians(lng2 - lng1)
    x = math.sin(dlmb) * math.cos(phi2)
    y = math.cos(phi1) * math.sin(phi2) - math.sin(phi1) * math.cos(phi2) * math.cos(dlmb)
    brng = math.degrees(math.atan2(x, y))
    return (brng + 360.0) % 360.0


def compass_ring_for_distance_km(d_km: float) -> str:
    if d_km <= _SAFE_RING_KM:
        return "safe"
    if d_km <= _CAUTION_RING_MAX_KM:
        return "caution"
    return "avoid"


def nearest_radar_zone_id(lat: float, lng: float) -> str:
    best_id = "A"
    best_d = float("inf")
    for zid, z in RADAR_ZONES.items():
        d = haversine_km(lat, lng, z["lat"], z["lng"])
        if d < best_d:
            best_d = d
            best_id = zid
    return best_id


def _demand_index_for_weather_zone(weather_zone: str) -> float:
    """Reuse demand stub shape from /api/demand (ZONE_DEMAND-style)."""
    from app.routes.demand import ZONE_DEMAND

    zone_data = ZONE_DEMAND.get(weather_zone, ZONE_DEMAND["Central"])
    hour = (datetime.utcnow().hour + 5) % 24  # IST
    is_peak = hour in zone_data["peak_hours"]
    demand = zone_data["base_index"] * (1.3 if is_peak else 0.85)
    return min(demand, 1.0)


def safety_score_from_conditions(conditions: dict) -> float:
    """0..1 from environmental triggers (server-side heuristic)."""
    triggered = get_triggered_thresholds(conditions)
    types = {t["trigger_type"] for t in triggered}
    if "FLOOD" in types or "CURFEW" in types:
        return 0.15
    score = 1.0
    for t in triggered:
        tt = t["trigger_type"]
        if tt == "RAIN":
            score -= 0.28
        elif tt == "AQI":
            score -= 0.22
        elif tt == "HEAT":
            score -= 0.25
    return max(0.0, min(1.0, score))


def base_zone_status(safety_score: float, conditions: dict) -> str:
    """
    Returns safe | caution | avoid (not 'best' — best is assigned in finalize_zone_payloads).
    """
    triggered = get_triggered_thresholds(conditions)
    types = {t["trigger_type"] for t in triggered}
    flood_curfew = ("FLOOD" in types) or ("CURFEW" in types)
    strike_curfew = ("STRIKE" in types) or ("CURFEW" in types)
    has_trigger = len(triggered) > 0

    if strike_curfew or safety_score < 0.40:
        return "avoid"

    if safety_score >= 0.70 and not has_trigger:
        return "safe"

    if 0.40 <= safety_score <= 0.69 or (has_trigger and not strike_curfew):
        return "caution"

    return "avoid"


def count_safe_zones_within_km(
    worker_lat: float,
    worker_lng: float,
    zone_snapshots: dict[str, dict],
    max_km: float = _NEARBY_KM,
) -> int:
    """Hubs within max_km that qualify as a 'safe' zone."""
    n = 0
    for zid, z in RADAR_ZONES.items():
        d = haversine_km(worker_lat, worker_lng, z["lat"], z["lng"])
        if d > max_km:
            continue
        cond = zone_snapshots[zid]["conditions"]
        safety = zone_snapshots[zid]["safety_score"]
        if base_zone_status(safety, cond) == "safe":
            n += 1
    return n


def all_nearby_zones_clear(
    worker_lat: float,
    worker_lng: float,
    worker_zone_id: str,
    zone_snapshots: dict[str, dict],
) -> bool:
    """No active trigger in any radar zone centroid within 6 km of worker."""
    for zid, z in RADAR_ZONES.items():
        d = haversine_km(worker_lat, worker_lng, z["lat"], z["lng"])
        if d > _NEARBY_KM:
            continue
        if len(get_triggered_thresholds(zone_snapshots[zid]["conditions"])) > 0:
            return False
    return True


def compute_verdict(
    worker_lat: float,
    worker_lng: float,
    worker_zone_id: str,
    zone_snapshots: dict[str, dict],
) -> dict[str, Any]:
    """
    Returns verdict dict: state, title, subtitle, pill_label.
    States: good | moderate | high_risk
    """
    w_cond = zone_snapshots[worker_zone_id]["conditions"]
    w_triggered = get_triggered_thresholds(w_cond)
    w_types = [t["trigger_type"] for t in w_triggered]
    w_types_set = set(w_types)

    severe = ("FLOOD" in w_types_set) or ("CURFEW" in w_types_set)
    multi = len(w_triggered) >= 2
    safe_within = count_safe_zones_within_km(worker_lat, worker_lng, zone_snapshots)

    rain_aqi_only = (
        len(w_triggered) == 1
        and w_types[0] in ("RAIN", "AQI")
    )

    nearby_all_clear = all_nearby_zones_clear(worker_lat, worker_lng, worker_zone_id, zone_snapshots)

    # high_risk first
    if severe or multi or safe_within == 0:
        return {
            "state": "high_risk",
            "title": "Stay home — protection active",
            "subtitle": _verdict_subtitle_high_risk(worker_zone_id, w_types_set, severe),
            "pill_label": "High risk",
        }

    # good: no trigger in worker zone AND all nearby zones have no triggers
    if len(w_triggered) == 0 and nearby_all_clear:
        return {
            "state": "good",
            "title": "Good to ride",
            "subtitle": "Conditions look steady around you. Pick a highlighted zone for the best boost.",
            "pill_label": "Good",
        }

    # moderate: one rain/AQI in worker zone, at least one safe zone within 6km
    if rain_aqi_only and safe_within >= 1:
        name = RADAR_ZONES[worker_zone_id]["name"]
        return {
            "state": "moderate",
            "title": "Be careful out there",
            "subtitle": _verdict_subtitle_moderate(name, zone_snapshots),
            "pill_label": "Moderate",
        }

    # Fallback: treat as high risk if moderate conditions not met but not good
    return {
        "state": "high_risk",
        "title": "Stay home — protection active",
        "subtitle": "Conditions are volatile in your area. Check alerts before heading out.",
        "pill_label": "High risk",
    }


def _verdict_subtitle_moderate(worker_area_name: str, zone_snapshots: dict[str, dict]) -> str:
    clear_names: list[str] = []
    for zid, snap in zone_snapshots.items():
        types = {t["trigger_type"] for t in get_triggered_thresholds(snap["conditions"])}
        if "FLOOD" in types or "CURFEW" in types:
            continue
        if snap["safety_score"] >= 0.70:
            clear_names.append(RADAR_ZONES[zid]["name"])
    if len(clear_names) >= 2:
        return (
            f"Rain active in {worker_area_name}. {clear_names[0]} and {clear_names[1]} are clear — "
            "good to ride there now."
        )
    if len(clear_names) == 1:
        return (
            f"Rain active in {worker_area_name}. {clear_names[0]} is clear — good to ride there now."
        )
    return f"Weather is uneven near {worker_area_name}. Follow the highlighted zone when it is safe."


def _verdict_subtitle_high_risk(worker_zone_id: str, types: set, severe: bool) -> str:
    if severe:
        return "A flood or curfew signal is active. Stay put — GigShield has your back."
    if len(types) >= 2:
        return "Multiple weather signals are active at once. Avoid non-essential trips."
    return "No safe riding pockets within 6 km right now. Wait for conditions to ease."


def build_zone_snapshots() -> dict[str, dict]:
    """Per radar zone: conditions, safety_score, distance-dependent status shell."""
    out: dict[str, dict] = {}
    for zid, meta in RADAR_ZONES.items():
        wz = meta["weather_zone"]
        conditions = get_zone_conditions(wz)
        safety = safety_score_from_conditions(conditions)
        out[zid] = {
            "conditions": conditions,
            "safety_score": safety,
            "weather_zone": wz,
        }
    return out


def _tags_for_zone(conditions: dict, status: str) -> list[str]:
    tags: list[str] = []
    trig_types = {t["trigger_type"] for t in get_triggered_thresholds(conditions)}
    if "RAIN" not in trig_types:
        tags.append("No heavy rain")
    if status in ("best", "safe"):
        tags.append("Low traffic")
    if status in ("best", "safe"):
        tags.append("High demand")
    if len(tags) < 3 and status == "caution":
        tags.append("Orders still flowing")
    return tags[:3]


def finalize_zone_payloads(
    worker_lat: float,
    worker_lng: float,
    zone_snapshots: dict[str, dict],
) -> list[dict[str, Any]]:
    """Compute per-zone API objects and sort."""
    rows: list[dict[str, Any]] = []

    for zid, meta in RADAR_ZONES.items():
        snap = zone_snapshots[zid]
        cond = snap["conditions"]
        safety = snap["safety_score"]
        wz = snap["weather_zone"]
        d_km = haversine_km(worker_lat, worker_lng, meta["lat"], meta["lng"])
        ring = compass_ring_for_distance_km(d_km)

        st = base_zone_status(safety, cond)

        demand = _demand_index_for_weather_zone(wz)
        composite = demand * 0.6 + safety * 0.4

        rows.append(
            {
                "id": zid,
                "name": meta["name"],
                "distance_km": round(d_km, 1),
                "eta_min": max(1, int(round((d_km / 22.0) * 60))),
                "status": st,
                "orders_active": int(8 + demand * 20 + (hash(zid) % 5)),
                "earnings_boost_inr": int(80 + demand * 220),
                "tags": _tags_for_zone(cond, st),
                "compass_angle_deg": int(round(bearing_deg(worker_lat, worker_lng, meta["lat"], meta["lng"]))),
                "compass_ring": ring,
                "recommended": False,
                "deep_link_lat": meta["lat"],
                "deep_link_lng": meta["lng"],
                "_composite": composite,
                "_ring_km": d_km,
            }
        )

    # best: highest composite among hubs on the safe ring (≤4 km) with base status "safe"
    best_candidates = [
        r
        for r in rows
        if r["status"] == "safe"
        and r["_ring_km"] <= _SAFE_RING_KM
    ]
    if best_candidates:
        winner = max(best_candidates, key=lambda r: r["_composite"])
        winner["status"] = "best"
        winner["earnings_boost_inr"] = int(winner["earnings_boost_inr"]) + 40
        winner["recommended"] = True
        wid = winner["id"]
        winner["tags"] = _tags_for_zone(zone_snapshots[wid]["conditions"], "best")
    else:
        safes = [r for r in rows if r["status"] == "safe"]
        if safes:
            top = max(safes, key=lambda r: r["earnings_boost_inr"])
            top["recommended"] = True

    for r in rows:
        r.pop("_composite", None)
        r.pop("_ring_km", None)

    def sort_key(r: dict) -> tuple:
        return (_STATUS_ORDER.get(r["status"], 9), -r["earnings_boost_inr"])

    rows.sort(key=sort_key)
    return rows


def compass_arrow_zone_id(zones: list[dict]) -> str:
    for z in zones:
        if z.get("recommended"):
            return z["id"]
    return zones[0]["id"] if zones else "A"


# ---------------------------------------------------------------------------
# Alert card generation — GET /api/radar/alerts
# ---------------------------------------------------------------------------

# Weather zone name -> single-letter radar zone IDs that map to it
_WEATHER_ZONE_TO_RADAR: dict[str, list[str]] = {
    "North":   [],
    "South":   ["D"],
    "East":    ["C"],
    "West":    [],
    "Central": ["A", "B"],
}

# Build the reverse map on import so we can look up radar zones for a
# worker_zone string quickly.
_RADAR_ZONE_TO_WEATHER: dict[str, str] = {
    zid: meta["weather_zone"] for zid, meta in RADAR_ZONES.items()
}


def _radar_zone_ids_for_worker_zone(worker_zone: str) -> list[str]:
    """Return all radar zone letter ids that share the same weather_zone as worker_zone."""
    # worker_zone is a radar letter (A-D) or a weather zone name (Central, etc.)
    if worker_zone in RADAR_ZONES:
        # It is a radar letter — return neighbours sharing the same weather_zone
        wz = RADAR_ZONES[worker_zone]["weather_zone"]
        return [zid for zid, meta in RADAR_ZONES.items() if meta["weather_zone"] == wz]
    # Fallback: treat as weather_zone name
    return _WEATHER_ZONE_TO_RADAR.get(worker_zone, list(RADAR_ZONES.keys()))


# ── Severity helpers ─────────────────────────────────────────────────────────

def _rain_severity(rain_mm_hr: float) -> str | None:
    if rain_mm_hr > 40:
        return "high"
    if rain_mm_hr >= 25:
        return "medium"
    return None


def _aqi_severity(aqi: int) -> str | None:
    if aqi > 400:
        return "high"
    if aqi >= 300:
        return "medium"
    return None


def _bool_severity(val: bool) -> str | None:
    return "high" if val else None


# ── Plain-language copy ──────────────────────────────────────────────────────

_RAIN_COPY: dict[str, tuple[str, str]] = {
    "high": (
        "Heavy rain disrupting rides",
        "Orders are dropping fast in your area \u00b7 shield is active",
    ),
    "medium": (
        "Rain picking up in your area",
        "Conditions are getting wet \u00b7 watch for order slowdowns",
    ),
}

_AQI_COPY: dict[str, tuple[str, str]] = {
    "high": (
        "Severe air pollution alert",
        "Air quality is dangerous right now \u00b7 limit outdoor exposure",
    ),
    "medium": (
        "Poor air quality building up",
        "Hazy conditions ahead \u00b7 consider a mask or take a break",
    ),
}

_FLOOD_COPY: tuple[str, str] = (
    "Flooding reported nearby",
    "Roads may be waterlogged \u00b7 avoid low-lying routes",
)

_CURFEW_COPY: tuple[str, str] = (
    "Curfew active in your zone",
    "Movement is restricted \u00b7 GigShield protection is running",
)

_HEAT_COPY: tuple[str, str] = (
    "Extreme heat warning",
    "Stay hydrated and take regular breaks \u00b7 avoid peak-sun hours",
)

_TRAFFIC_WATCH_COPY: tuple[str, str] = (
    "Unusual traffic build-up detected",
    "Congestion is higher than normal \u00b7 expect longer pickup times",
)

_STRIKE_WATCH_COPY: tuple[str, str] = (
    "Local disruption signal detected",
    "Unverified reports of road disruption in your area \u00b7 ride with care",
)

_ALL_CLEAR_COPY: tuple[str, str] = (
    "All clear in your area",
    "Good conditions for riding \u00b7 get out there!",
)


# ── Alert builders ───────────────────────────────────────────────────────────

def _make_alert(
    alert_id: str,
    severity: str,
    title: str,
    subtitle: str,
    alert_type: str,
    zone_ids: list[str],
) -> dict[str, Any]:
    return {
        "id": alert_id,
        "severity": severity,
        "title": title,
        "subtitle": subtitle,
        "type": alert_type,
        "zone_ids_affected": zone_ids,
        "created_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    }


def _demand_is_abnormal(weather_zone: str) -> bool:
    """True when current hour demand is significantly higher than the baseline."""
    from app.routes.demand import ZONE_DEMAND
    zone_data = ZONE_DEMAND.get(weather_zone, ZONE_DEMAND["Central"])
    hour = (datetime.utcnow().hour + 5) % 24  # IST
    is_peak = hour in zone_data["peak_hours"]
    # Signal only when outside peak but demand hash marks it as spiking
    return not is_peak and hash(weather_zone + str(datetime.utcnow().day)) % 5 == 0


def build_alerts(
    worker_zone: str,
) -> dict[str, Any]:
    """
    Aggregate alert cards for a worker's zone.

    Parameters
    ----------
    worker_zone : str
        Radar zone letter (A-D) or weather zone name (Central, North, …).

    Returns
    -------
    dict with:
      alerts       – list of alert dicts (may be empty when all_clear=True)
      all_clear    – bool
    """
    radar_ids = _radar_zone_ids_for_worker_zone(worker_zone)
    if not radar_ids:
        radar_ids = list(RADAR_ZONES.keys())

    # Deduplicate: one alert per trigger type, merged across radar zones
    seen_types: dict[str, list[str]] = {}   # trigger_type -> affected radar zone ids
    alerts: list[dict[str, Any]] = []

    for zid in radar_ids:
        meta = RADAR_ZONES[zid]
        wz   = meta["weather_zone"]
        cond = get_zone_conditions(wz)

        rain_mm_hr     = float(cond.get("rain_mm_hr", 0.0))
        aqi            = int(cond.get("aqi", 0))
        flood_alert    = bool(cond.get("flood_alert", False))
        curfew_active  = bool(cond.get("curfew_active", False))
        temp_c         = float(cond.get("temp_c", 0.0))

        def _note(trigger_type: str) -> None:
            seen_types.setdefault(trigger_type, [])
            if zid not in seen_types[trigger_type]:
                seen_types[trigger_type].append(zid)

        rain_sev  = _rain_severity(rain_mm_hr)
        if rain_sev:
            _note("RAIN")

        aqi_sev = _aqi_severity(aqi)
        if aqi_sev:
            _note("AQI")

        if flood_alert:
            _note("FLOOD")

        if curfew_active:
            _note("CURFEW")

        if temp_c > 42:
            _note("HEAT")

        # Traffic watch: demand spike proxy
        if _demand_is_abnormal(wz):
            _note("TRAFFIC")

    # Build one alert per seen trigger type ---------------------------------
    for trigger_type, affected_zone_ids in seen_types.items():
        # Re-derive severity from the first affected radar zone's conditions
        first_zid = affected_zone_ids[0]
        wz        = RADAR_ZONES[first_zid]["weather_zone"]
        cond      = get_zone_conditions(wz)

        rain_mm_hr    = float(cond.get("rain_mm_hr", 0.0))
        aqi           = int(cond.get("aqi", 0))
        flood_alert   = bool(cond.get("flood_alert", False))
        curfew_active = bool(cond.get("curfew_active", False))
        temp_c        = float(cond.get("temp_c", 0.0))

        alert_id = f"alert_{trigger_type.lower()}_{first_zid.lower()}"

        if trigger_type == "RAIN":
            sev = _rain_severity(rain_mm_hr) or "watch"
            title, subtitle = _RAIN_COPY.get(sev, _RAIN_COPY["medium"])
            alerts.append(_make_alert(alert_id, sev, title, subtitle, "RAIN", affected_zone_ids))

        elif trigger_type == "AQI":
            sev = _aqi_severity(aqi) or "watch"
            title, subtitle = _AQI_COPY.get(sev, _AQI_COPY["medium"])
            alerts.append(_make_alert(alert_id, sev, title, subtitle, "AQI", affected_zone_ids))

        elif trigger_type == "FLOOD":
            title, subtitle = _FLOOD_COPY
            alerts.append(_make_alert(alert_id, "high", title, subtitle, "FLOOD", affected_zone_ids))

        elif trigger_type == "CURFEW":
            title, subtitle = _CURFEW_COPY
            alerts.append(_make_alert(alert_id, "high", title, subtitle, "CURFEW", affected_zone_ids))

        elif trigger_type == "HEAT":
            title, subtitle = _HEAT_COPY
            alerts.append(_make_alert(alert_id, "high", title, subtitle, "HEAT", affected_zone_ids))

        elif trigger_type == "TRAFFIC":
            title, subtitle = _TRAFFIC_WATCH_COPY
            alerts.append(_make_alert(alert_id, "watch", title, subtitle, "TRAFFIC", affected_zone_ids))

        elif trigger_type == "STRIKE":
            title, subtitle = _STRIKE_WATCH_COPY
            alerts.append(_make_alert(alert_id, "watch", title, subtitle, "STRIKE", affected_zone_ids))

    # Sort: high > medium > low > watch
    _SEV_ORDER = {"high": 0, "medium": 1, "low": 2, "watch": 3}
    alerts.sort(key=lambda a: _SEV_ORDER.get(a["severity"], 9))

    all_clear = len(alerts) == 0
    return {"alerts": alerts, "all_clear": all_clear}


# ---------------------------------------------------------------------------
# Radar Forecast — GET /api/radar/forecast
# ---------------------------------------------------------------------------

def build_radar_forecast(worker_id: str, worker_zone: str, hours: int = 4) -> dict[str, Any]:
    """
    Returns a 4-hour forecast for the worker's zone with verdict and time blocks.
    """
    # Get current conditions
    weather_zone_name = worker_zone
    if worker_zone in RADAR_ZONES:
        weather_zone_name = RADAR_ZONES[worker_zone]["weather_zone"]
    
    cond = get_zone_conditions(weather_zone_name)
    rain_mm_hr = float(cond.get("rain_mm_hr", 0.0))
    flood = bool(cond.get("flood_alert", False))
    
    # Mock forecast logic - in real app would use weather API
    now = datetime.now()
    
    # Round to nearest 15 mins for labels
    def round_time(dt):
        mins = (dt.minute // 15) * 15
        return dt.replace(minute=mins, second=0, microsecond=0)
    
    def fmt_time(dt):
        return dt.strftime("%I:%M %p").lstrip("0")
    
    def fmt_hour(dt):
        return dt.strftime("%I %p").lstrip("0")
    
    t0 = round_time(now)
    t1_45 = t0 + timedelta(hours=1, minutes=45)
    t3 = t0 + timedelta(hours=3)
    t5 = t0 + timedelta(hours=5)
    
    # Always return the specified response shape
    verdict = {
        "state": "good",
        "title": "Clears up by 2 PM",
        "subtitle": "Move to Zone C before 1:45 PM to catch the post-rain surge. Peak window 3–5 PM."
    }
    
    blocks = [
        {
            "label": f"Now — {fmt_time(t1_45)}",
            "status": "active",
            "badge": "Rain active",
            "severity": "high",
            "fill_pct": 80,
            "subtitle": "Stay in Zone A or C · protection auto-on in Zone B"
        },
        {
            "label": f"{fmt_time(t1_45)} — {fmt_time(t3)}",
            "status": "clearing",
            "badge": "Clearing",
            "severity": "medium",
            "fill_pct": 40,
            "subtitle": "Rain easing · demand rebuilding · good time to move"
        },
        {
            "label": f"{fmt_time(t3)} — {fmt_time(t5)}",
            "status": "peak",
            "badge": "Peak window",
            "severity": "ok",
            "fill_pct": 12,
            "subtitle": "All zones clear · highest order volume today"
        }
    ]
    
    return {
        "verdict": verdict,
        "blocks": blocks,
        "best_window_label": "3–5 PM",
        "best_window_est_inr": 380,
        "best_window_pct_above_avg": 40
    }
