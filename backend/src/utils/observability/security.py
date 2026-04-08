import os
from fastapi import Request
from fastapi.responses import Response

METRICS_TOKEN = os.getenv("METRICS_TOKEN", "change-me")


async def metrics_auth(request: Request):
    auth = request.headers.get("Authorization")
    if auth != f"Bearer {METRICS_TOKEN}":
        return Response(status_code=403)
 