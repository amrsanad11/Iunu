from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # APP
    APP_NAME: str
    APP_VERSION: str
    APP_DESCRIPTION: str

    # POSTGRES
    POSTGRES_USERNAME: str
    POSTGRES_PASSWORD: str
    POSTGRES_HOST: str
    POSTGRES_PORT: int
    POSTGRES_MAIN_DATABASE: str

    # METRICS
    METRICS_TOKEN: str


    class Config:
        env_file = ".env"


def get_settings():
    return Settings() # type: ignore

