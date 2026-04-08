# core/exceptions.py
from fastapi import status
from typing import Any, Dict, Optional


class PlazaException(Exception):
    """Base exception for MYPLAZA application"""

    def __init__(self, message: str, status_code: int = 500, details: Optional[Dict[str, Any]] = None):
        self.message = message
        self.status_code = status_code
        self.details = details or {}
        super().__init__(self.message)


class AuthenticationError(PlazaException):
    """Raised when authentication fails"""

    def __init__(self, message: str = "Authentication failed"):
        super().__init__(message, status_code=status.HTTP_401_UNAUTHORIZED)


class AuthorizationError(PlazaException):
    """Raised when user doesn't have permission"""

    def __init__(self, message: str = "Permission denied"):
        super().__init__(message, status_code=status.HTTP_403_FORBIDDEN)


class NotFoundError(PlazaException):
    """Raised when resource is not found"""

    def __init__(self, message: str = "Resource not found"):
        super().__init__(message, status_code=status.HTTP_404_NOT_FOUND)


class ValidationError(PlazaException):
    """Raised when validation fails"""

    def __init__(self, message: str = "Validation error", details: Optional[Dict[str, Any]] = None):
        super().__init__(message, status_code=status.HTTP_400_BAD_REQUEST, details=details)


class DuplicateError(PlazaException):
    """Raised when trying to create duplicate resource"""

    def __init__(self, message: str = "Resource already exists"):
        super().__init__(message, status_code=status.HTTP_409_CONFLICT)


class PaymentError(PlazaException):
    """Raised when payment processing fails"""

    def __init__(self, message: str = "Payment processing failed"):
        super().__init__(message, status_code=status.HTTP_402_PAYMENT_REQUIRED)


class InsufficientFundsError(PlazaException):
    """Raised when wallet has insufficient funds"""

    def __init__(self, message: str = "Insufficient funds"):
        super().__init__(message, status_code=status.HTTP_402_PAYMENT_REQUIRED)


class InvalidTokenError(PlazaException):
    """Raised when token is invalid or expired"""

    def __init__(self, message: str = "Invalid or expired token"):
        super().__init__(message, status_code=status.HTTP_401_UNAUTHORIZED)


class RateLimitError(PlazaException):
    """Raised when rate limit is exceeded"""

    def __init__(self, message: str = "Rate limit exceeded"):
        super().__init__(message, status_code=status.HTTP_429_TOO_MANY_REQUESTS)
