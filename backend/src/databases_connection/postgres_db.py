from sqlalchemy.ext.asyncio import (
    create_async_engine,
    AsyncSession,
    async_sessionmaker,
)
from helpers.config import Settings
from collections.abc import AsyncGenerator

settings = Settings()# type: ignore 

DATABASE_URL = (
    f"postgresql+asyncpg://"
    f"{settings.POSTGRES_USERNAME}:"
    f"{settings.POSTGRES_PASSWORD}@"
    f"{settings.POSTGRES_HOST}:"
    f"{settings.POSTGRES_PORT}/"
    f"{settings.POSTGRES_MAIN_DATABASE}"
)

engine = create_async_engine(
    DATABASE_URL,
    pool_size=10,            # number of persistent connections
    max_overflow=20,         # extra connections under load
    pool_timeout=30,         # seconds to wait before giving up
    pool_recycle=1800,       # recycle connections every 30 min
    pool_pre_ping=True,      # check if connection is alive
    echo=False,              # NEVER True in prod
)


AsyncSessionLocal = async_sessionmaker(
    bind=engine,
    class_=AsyncSession,
    expire_on_commit=False,
    autoflush=False,
    autocommit=False,
)



async def get_db() -> AsyncGenerator[AsyncSession, None]:
    async with AsyncSessionLocal() as session:
        yield session