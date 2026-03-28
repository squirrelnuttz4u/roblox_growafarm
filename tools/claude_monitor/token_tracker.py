"""
Token Usage Tracker for Claude Code CLI.

Tracks tokens in/out by session, day, week, and month.
Persists data to a local JSON file for historical reporting.
"""

import json
import os
import time
from datetime import datetime, timedelta
from pathlib import Path


DATA_DIR = Path.home() / ".claude_monitor"
TOKEN_FILE = DATA_DIR / "token_usage.json"


def _ensure_data_dir():
    DATA_DIR.mkdir(parents=True, exist_ok=True)


def _load_data():
    _ensure_data_dir()
    if TOKEN_FILE.exists():
        with open(TOKEN_FILE, "r") as f:
            return json.load(f)
    return {"sessions": [], "current_session": None}


def _save_data(data):
    _ensure_data_dir()
    with open(TOKEN_FILE, "w") as f:
        json.dump(data, f, indent=2)


def start_session(session_id=None):
    """Start a new token tracking session."""
    data = _load_data()
    session = {
        "id": session_id or f"session_{int(time.time())}",
        "start_time": datetime.now().isoformat(),
        "end_time": None,
        "entries": [],
        "totals": {"tokens_in": 0, "tokens_out": 0, "cache_read": 0, "cache_write": 0},
    }
    data["current_session"] = session
    _save_data(data)
    return session["id"]


def record_usage(tokens_in=0, tokens_out=0, cache_read=0, cache_write=0, agent_name="main"):
    """Record a token usage entry for the current session."""
    data = _load_data()
    if not data["current_session"]:
        start_session()
        data = _load_data()

    entry = {
        "timestamp": datetime.now().isoformat(),
        "agent": agent_name,
        "tokens_in": tokens_in,
        "tokens_out": tokens_out,
        "cache_read": cache_read,
        "cache_write": cache_write,
    }
    data["current_session"]["entries"].append(entry)
    data["current_session"]["totals"]["tokens_in"] += tokens_in
    data["current_session"]["totals"]["tokens_out"] += tokens_out
    data["current_session"]["totals"]["cache_read"] += cache_read
    data["current_session"]["totals"]["cache_write"] += cache_write
    _save_data(data)


def end_session():
    """End the current session and archive it."""
    data = _load_data()
    if data["current_session"]:
        data["current_session"]["end_time"] = datetime.now().isoformat()
        data["sessions"].append(data["current_session"])
        data["current_session"] = None
        _save_data(data)


def get_session_stats():
    """Get token stats for the current session."""
    data = _load_data()
    if data["current_session"]:
        return data["current_session"]["totals"]
    return {"tokens_in": 0, "tokens_out": 0, "cache_read": 0, "cache_write": 0}


def _filter_sessions_by_range(sessions, start_dt):
    """Filter sessions that overlap with the given time range."""
    result = []
    for s in sessions:
        s_start = datetime.fromisoformat(s["start_time"])
        if s_start >= start_dt:
            result.append(s)
    return result


def get_period_stats(period="day"):
    """Get aggregated token stats for a time period: 'day', 'week', 'month'."""
    data = _load_data()
    now = datetime.now()

    if period == "day":
        start = now.replace(hour=0, minute=0, second=0, microsecond=0)
    elif period == "week":
        start = (now - timedelta(days=now.weekday())).replace(hour=0, minute=0, second=0, microsecond=0)
    elif period == "month":
        start = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    else:
        start = now.replace(hour=0, minute=0, second=0, microsecond=0)

    all_sessions = data.get("sessions", [])
    if data.get("current_session"):
        all_sessions = all_sessions + [data["current_session"]]

    filtered = _filter_sessions_by_range(all_sessions, start)

    totals = {"tokens_in": 0, "tokens_out": 0, "cache_read": 0, "cache_write": 0, "session_count": len(filtered)}
    for s in filtered:
        totals["tokens_in"] += s["totals"]["tokens_in"]
        totals["tokens_out"] += s["totals"]["tokens_out"]
        totals["cache_read"] += s["totals"]["cache_read"]
        totals["cache_write"] += s["totals"]["cache_write"]

    return totals


def get_all_stats():
    """Get stats across all time periods."""
    return {
        "session": get_session_stats(),
        "day": get_period_stats("day"),
        "week": get_period_stats("week"),
        "month": get_period_stats("month"),
    }


def get_hourly_breakdown():
    """Get token usage broken down by hour for today."""
    data = _load_data()
    now = datetime.now()
    today_start = now.replace(hour=0, minute=0, second=0, microsecond=0)

    hourly = {}
    for h in range(24):
        hourly[h] = {"tokens_in": 0, "tokens_out": 0}

    all_sessions = data.get("sessions", []) + ([data["current_session"]] if data.get("current_session") else [])

    for s in all_sessions:
        for entry in s.get("entries", []):
            ts = datetime.fromisoformat(entry["timestamp"])
            if ts >= today_start:
                hourly[ts.hour]["tokens_in"] += entry["tokens_in"]
                hourly[ts.hour]["tokens_out"] += entry["tokens_out"]

    return hourly


def get_daily_breakdown(days=7):
    """Get token usage broken down by day for the last N days."""
    data = _load_data()
    now = datetime.now()
    start = (now - timedelta(days=days - 1)).replace(hour=0, minute=0, second=0, microsecond=0)

    daily = {}
    for d in range(days):
        day = (start + timedelta(days=d)).strftime("%Y-%m-%d")
        daily[day] = {"tokens_in": 0, "tokens_out": 0}

    all_sessions = data.get("sessions", []) + ([data["current_session"]] if data.get("current_session") else [])

    for s in all_sessions:
        for entry in s.get("entries", []):
            ts = datetime.fromisoformat(entry["timestamp"])
            if ts >= start:
                day_key = ts.strftime("%Y-%m-%d")
                if day_key in daily:
                    daily[day_key]["tokens_in"] += entry["tokens_in"]
                    daily[day_key]["tokens_out"] += entry["tokens_out"]

    return daily


def generate_demo_data():
    """Generate realistic demo data for showcasing the dashboard."""
    import random

    _ensure_data_dir()
    data = {"sessions": [], "current_session": None}
    now = datetime.now()

    # Generate sessions over the past 30 days
    for days_ago in range(30, -1, -1):
        day = now - timedelta(days=days_ago)
        sessions_per_day = random.randint(1, 5)

        for _ in range(sessions_per_day):
            hour = random.randint(8, 22)
            session_start = day.replace(hour=hour, minute=random.randint(0, 59), second=0, microsecond=0)
            duration_minutes = random.randint(5, 120)

            entries = []
            num_entries = random.randint(3, 25)
            agents = ["main", "Explore", "general-purpose", "Plan", "test-runner"]
            session_totals = {"tokens_in": 0, "tokens_out": 0, "cache_read": 0, "cache_write": 0}

            for j in range(num_entries):
                entry_time = session_start + timedelta(minutes=j * (duration_minutes / num_entries))
                t_in = random.randint(500, 15000)
                t_out = random.randint(200, 8000)
                c_read = random.randint(0, 5000)
                c_write = random.randint(0, 2000)

                entries.append({
                    "timestamp": entry_time.isoformat(),
                    "agent": random.choice(agents),
                    "tokens_in": t_in,
                    "tokens_out": t_out,
                    "cache_read": c_read,
                    "cache_write": c_write,
                })
                session_totals["tokens_in"] += t_in
                session_totals["tokens_out"] += t_out
                session_totals["cache_read"] += c_read
                session_totals["cache_write"] += c_write

            session = {
                "id": f"session_{int(session_start.timestamp())}",
                "start_time": session_start.isoformat(),
                "end_time": (session_start + timedelta(minutes=duration_minutes)).isoformat(),
                "entries": entries,
                "totals": session_totals,
            }
            data["sessions"].append(session)

    # Create a current active session
    current_start = now - timedelta(minutes=random.randint(5, 45))
    current_entries = []
    current_totals = {"tokens_in": 0, "tokens_out": 0, "cache_read": 0, "cache_write": 0}
    agents = ["main", "Explore", "general-purpose", "Plan"]

    for j in range(random.randint(5, 15)):
        entry_time = current_start + timedelta(minutes=j * 2)
        t_in = random.randint(1000, 12000)
        t_out = random.randint(500, 6000)
        c_read = random.randint(0, 4000)
        c_write = random.randint(0, 1500)

        current_entries.append({
            "timestamp": entry_time.isoformat(),
            "agent": random.choice(agents),
            "tokens_in": t_in,
            "tokens_out": t_out,
            "cache_read": c_read,
            "cache_write": c_write,
        })
        current_totals["tokens_in"] += t_in
        current_totals["tokens_out"] += t_out
        current_totals["cache_read"] += c_read
        current_totals["cache_write"] += c_write

    data["current_session"] = {
        "id": f"session_{int(current_start.timestamp())}",
        "start_time": current_start.isoformat(),
        "end_time": None,
        "entries": current_entries,
        "totals": current_totals,
    }

    _save_data(data)
    return len(data["sessions"]), len(current_entries)
