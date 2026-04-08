from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from typing import List
from databases_connection.postgres_db import get_db
# from AI.recommendation_system.recommendation_system import RecommendationService
from schemas.customer.product.get_products import GetProductsResponse

router = APIRouter()


# def get_recommendation_service(db: Session = Depends(get_db)) -> RecommendationService:
#     return RecommendationService(db)


@router.get("/popular", response_model=List[GetProductsResponse])
def get_popular_products(
    limit: int = 10,
    # service: RecommendationService = Depends(get_recommendation_service)
):
    """
    Get popular products based on sales and views.
    """
    # return service.get_popular_products(limit)


@router.get("/new-arrivals", response_model=List[GetProductsResponse])
def get_new_arrivals(
    limit: int = 10,
    # service: RecommendationService = Depends(get_recommendation_service)
):
    """
    Get newest products.
    """
    # return service.get_new_arrivals(limit)


@router.get("/user/{user_id}", response_model=List[GetProductsResponse])
def get_user_recommendations(
    user_id: str,
    limit: int = 10,
    # service: RecommendationService = Depends(get_recommendation_service)
):
    """
    Get personalized recommendations for a user based on purchase history.
    """
    # return service.get_recommendations_for_user(user_id, limit)


@router.get("/product/{product_id}/similar", response_model=List[GetProductsResponse])
def get_similar_products(
    product_id: str,
    limit: int = 10,
    # service: RecommendationService = Depends(get_recommendation_service)
):
    """
    Get similar products to the given product (e.g. same category).
    """
    # return service.get_similar_products(product_id, limit)
