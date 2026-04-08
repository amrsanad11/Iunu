from enum import Enum


class CheckDatabaseEnum(str, Enum):
    DATABASE_CONNECTED_SUCCESSFULLY = "✅ Database connected successfully"
    DATABASE_DISCONNECTED_SUCCESSFULLY = "✅ Database disconnected successfully"

    DATABASE_CONNECTION_ERROR = "❌ Database connection error"
    DATABASE_DISCONNECTION_ERROR = "❌ Database disconnection error"

    DATABASE_CONNECTION_TIMEOUT = "❌ Database connection timeout"
    DATABASE_DISCONNECTION_TIMEOUT = "❌ Database disconnection timeout"

    DATABASE_CONNECTION_REJECTED = "❌ Database connection rejected"
    DATABASE_DISCONNECTION_REJECTED = "❌ Database disconnection rejected"

    DATABASE_CONNECTION_FAILED = "❌ Database connection failed"
    DATABASE_DISCONNECTION_FAILED = "❌ Database disconnection failed"
    
    DATABASE_HEALTH_CHECK_SUCCESS = "✅ Database health check successful"
    DATABASE_HEALTH_CHECK_ERROR = "❌ Database health check failed"

    DATABASE_HEALTH_CHECK_TIMEOUT = "❌ Database health check timeout"
    DATABASE_HEALTH_CHECK_REJECTED = "❌ Database health check rejected"
    DATABASE_HEALTH_CHECK_FAILED = "❌ Database health check failed"

    DATABASE_RUNING = "✅ Database is running"