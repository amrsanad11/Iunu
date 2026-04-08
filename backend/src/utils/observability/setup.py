from fastapi import FastAPI, Depends
from fastapi.responses import Response
from prometheus_client import generate_latest, CONTENT_TYPE_LATEST 
from .middleware import ObservabilityMiddleware
from .security import metrics_auth


def setup_observability(app: FastAPI):
    app.add_middleware(ObservabilityMiddleware)

    @app.get("/metrics", include_in_schema=False)
    async def metrics(auth=Depends(metrics_auth)):
        return Response(
            generate_latest(),
            media_type=CONTENT_TYPE_LATEST,
        )
