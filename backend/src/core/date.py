# core/utils/time.py
from datetime import datetime

def now():
    return datetime.now()

def time_ago(dt: datetime):
    diff = datetime.now() - dt
    s = diff.total_seconds()
    if s < 60: return f"{int(s)}s ago"
    if s < 3600: return f"{int(s//60)}m ago"
    if s < 86400: return f"{int(s//3600)}h ago"
    return f"{int(s//86400)}d ago"
