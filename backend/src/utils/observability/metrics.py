from prometheus_client import Counter, Histogram, Gauge

# -------------------------
# RED Metrics
# -------------------------
REQUEST_COUNT = Counter(
    "http_requests_total",
    "Total HTTP requests",
    ["method", "endpoint", "status"],
)

REQUEST_LATENCY = Histogram(
    "http_request_duration_seconds",
    "HTTP request latency",
    ["method", "endpoint"],
    buckets=(0.05, 0.1, 0.2, 0.5, 1, 2, 5),
)
 
REQUEST_ERRORS = Counter(
    "http_request_errors_total",
    "HTTP 5xx errors",
    ["method", "endpoint"],
)

# -------------------------
# USE Metrics
# -------------------------
IN_FLIGHT_REQUESTS = Gauge(
    "http_requests_in_flight",
    "In-flight HTTP requests",
    ["endpoint"],
)
