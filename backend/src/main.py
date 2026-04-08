from fastapi import FastAPI, Depends
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession
from contextlib import asynccontextmanager
from dotenv import load_dotenv
import uvicorn

from utils.observability.setup import setup_observability
from databases_connection.postgres_db import engine, get_db
from helpers.config import get_settings
from enums.check_database import CheckDatabaseEnum

load_dotenv()

settings = get_settings()


@asynccontextmanager
async def lifespan(app: FastAPI):
    try:
        # Postgres
        async with engine.connect() as conn:
            await conn.execute(text("SELECT 1"))
        print("Postgres :" + CheckDatabaseEnum.DATABASE_CONNECTED_SUCCESSFULLY.value)
    except Exception as e:
        print(CheckDatabaseEnum.DATABASE_CONNECTION_ERROR.value)
        raise

    yield

    await engine.dispose()
    await mysql_engine.dispose() # type: ignore
    print(CheckDatabaseEnum.DATABASE_DISCONNECTED_SUCCESSFULLY.value)


app = FastAPI(
    lifespan=lifespan,
    title=settings.APP_NAME,
    description=settings.APP_DESCRIPTION,
    version=settings.APP_VERSION,
)

setup_observability(app)


@app.get("/health")
async def health_check():
    return {
        "status": CheckDatabaseEnum.DATABASE_HEALTH_CHECK_SUCCESS.value,
        "service": settings.APP_NAME,
    }


@app.get("/health/db")
async def database_health(db: AsyncSession = Depends(get_db)):
    try:
        result = await db.execute(
            text("SELECT current_database() AS db_name")
        )
        row = result.mappings().first()

        return {
            "status": CheckDatabaseEnum.DATABASE_HEALTH_CHECK_SUCCESS.value,
            "database": row["db_name"] if row else "unknown",
        }

    except Exception as e:
        return {
            "status": CheckDatabaseEnum.DATABASE_HEALTH_CHECK_ERROR.value,
            "error": str(e),
        }


@app.get("/")
async def root():
    return {
        "service": settings.APP_NAME,
        "version": settings.APP_VERSION,
        "status": CheckDatabaseEnum.DATABASE_RUNING.value,
        "docs": "/docs",
    }


if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000)
