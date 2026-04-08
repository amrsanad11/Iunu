import time
import re
import uuid
from fastapi import Request
from starlette.middleware.base import BaseHTTPMiddleware
from .metrics import (
    REQUEST_COUNT,
    REQUEST_LATENCY,
    REQUEST_ERRORS,
    IN_FLIGHT_REQUESTS,
)

EXCLUDED_PATHS = {"/metrics"}

UUID_REGEX = re.compile(r"/[0-9a-fA-F-]{32,36}")
NUM_REGEX = re.compile(r"/\d+")


def normalize(path: str) -> str:
    path = UUID_REGEX.sub("/{uuid}", path)
    path = NUM_REGEX.sub("/{id}", path)
    return path


class ObservabilityMiddleware(BaseHTTPMiddleware):
    async def dispatch(self, request: Request, call_next):
        path = request.url.path

        if path in EXCLUDED_PATHS:
            return await call_next(request)

        endpoint = normalize(path)
        method = request.method
        trace_id = request.headers.get("X-Trace-Id", str(uuid.uuid4()))
        status = 500  # default if crash occurs
        response = None  # Initialize response to avoid UnboundLocalError

        start = time.perf_counter()
        IN_FLIGHT_REQUESTS.labels(endpoint=endpoint).inc()

        try:
            response = await call_next(request)
            status = response.status_code 

            if status >= 500:
                REQUEST_ERRORS.labels(method, endpoint).inc()
 
        except Exception:
            REQUEST_ERRORS.labels(method, endpoint).inc()
            raise

        finally:
            duration = time.perf_counter() - start

            REQUEST_LATENCY.labels(method, endpoint).observe(duration)
            REQUEST_COUNT.labels(method, endpoint, status).inc()
            IN_FLIGHT_REQUESTS.labels(endpoint=endpoint).dec()

            # Only set header if response exists (no exception occurred)
            if response is not None:
                response.headers["X-Trace-Id"] = trace_id

        return response
