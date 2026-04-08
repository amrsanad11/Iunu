# core/response.py
from typing import Any, Optional, Dict, List
from pydantic import BaseModel


class SuccessResponse(BaseModel):
    """Standard success response"""
    status: str = "success"
    message: str
    data: Optional[Any] = None


class ErrorResponse(BaseModel):
    """Standard error response"""
    status: str = "error"
    message: str
    details: Optional[Dict[str, Any]] = None


class PaginatedResponse(BaseModel):
    """Paginated response"""
    status: str = "success"
    message: str
    data: List[Any]
    pagination: Dict[str, Any]


def success_response(message: str, data: Any = None) -> Dict[str, Any]:
    """Create success response"""
    return {
        "status": "success",
        "message": message,
        "data": data
    }


def error_response(message: str, details: Optional[Dict[str, Any]] = None) -> Dict[str, Any]:
    """Create error response"""
    response = {
        "status": "error",
        "message": message
    }
    if details:
        response["details"] = details
    return response


def paginated_response(
    message: str,
    data: List[Any],
    page: int,
    limit: int,
    total: int
) -> Dict[str, Any]:
    """Create paginated response"""
    total_pages = (total + limit - 1) // limit if limit > 0 else 0

    return {
        "status": "success",
        "message": message,
        "data": data,
        "pagination": {
            "page": page,
            "limit": limit,
            "total": total,
            "total_pages": total_pages,
            "has_next": page < total_pages,
            "has_prev": page > 1
        }
    }
