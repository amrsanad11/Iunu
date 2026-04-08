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
    
    # JWT Configuration
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 300
    REFRESH_TOKEN_EXPIRE_MINUTES: int = 10080

    # Application Settings
    DEBUG: bool = True
    ENVIRONMENT: str = "development"
    CORS_ORIGINS: str = "http://localhost:8000"


    # Email Configuration (SMTP)
    SMTP_HOST: str = "smtp.gmail.com"
    SMTP_PORT: int = 587
    SMTP_USER: str = "your-email@gmail.com"
    SMTP_PASSWORD: str = "your-app-password"
    SMTP_FROM: str = "noreply@myplaza.com"
    SMTP_FROM_NAME: str = "MYPLAZA"

    # SMS Configuration
    SMS_API_KEY: str = "your-sms-api-key"
    SMS_SENDER: str = "MYPLAZA"

    # Upload Configuration
    UPLOAD_DIR: str = "uploads/"
    MAX_FILE_SIZE: int = 5242880
    ALLOWED_IMAGE_EXTENSIONS: str = "jpg,jpeg,png,gif,webp"
    ALLOWED_DOCUMENT_EXTENSIONS: str = "pdf,doc,docx"

    # Payment Gateways
    PAYMOB_API_KEY: str = "your-paymob-api-key"
    PAYMOB_INTEGRATION_ID: str = "your-paymob-integration-id"
    PAYMOB_IFRAME_ID: str = "your-paymob-iframe-id"



    # Redis Configuration (Optional - for caching)
    REDIS_HOST: str = "localhost"
    REDIS_PORT: int = 6379
    REDIS_DB: int = 0
    REDIS_PASSWORD: str = ""

    # Rate Limiting
    RATE_LIMIT_PER_MINUTE: int = 60


    class Config:
        env_file = ".env"


def get_settings():
    return Settings() # type: ignore

