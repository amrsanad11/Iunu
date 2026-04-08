import asyncio
import sys

if sys.platform == "win32":
    # Use ProactorEventLoop which uses IOCP (much better on Windows, no select() limit)
    asyncio.set_event_loop_policy(asyncio.WindowsProactorEventLoopPolicy())
    
    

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

from routes.customer.search import search as common_search
from routes.customer.recommendation import recommendations as common_recommendations
from routes.customer.categorycopy import categories as common_categories
from routes.customer.cart import cart
from routes.customer.address import addresses
from routes.customer.wishlist import wishlist
from routes.customer.banner import banners as common_banners
from routes.customer.notification import notifications
from routes.customer.category import category as categories
from routes.customer.product import product as products
from routes.customer.webhook import payment as common_webhooks
from routes.customer.review import reviews
from routes.customer.profile import profile
from routes.customer.order import orders
from routes.customer.auth import (
    login,
    register,
    social_login,
    verify_otp,
    send_otp,
    refresh_token,
    reset_password,
    change_password,
)

# from apps.plaza_common.banner import banners as common_banners
from routes.admin.product.products import router as admin_products
from routes.admin.order.orders import router as admin_orders
from routes.admin.user.users import router as admin_users
from routes.admin.banners.banner import router as admin_banners
from routes.admin.categories.category import router as admin_categories
from routes.admin.dashboards.dashboard import router as admin_dashboard
from routes.admin.review.reviews import router as admin_reviews
from routes.admin.payout.payouts import router as admin_payouts


from fastapi.staticfiles import StaticFiles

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
    # await mysql_engine.dispose()  # type: ignore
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
        result = await db.execute(text("SELECT current_database() AS db_name"))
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


app.mount("/api/v1/upload", StaticFiles(directory="images"), name="upload")


# ✅ Import and Register Routers
# Customer Auth Routes

app.include_router(
    login.router, prefix="/api/v1/customer/auth/login", tags=["Customer - Auth"]
)
app.include_router(
    register.router, prefix="/api/v1/customer/auth/register", tags=["Customer - Auth"]
)
app.include_router(
    social_login.router,
    prefix="/api/v1/customer/auth/social-login",
    tags=["Customer - Auth"],
)
app.include_router(
    verify_otp.router,
    prefix="/api/v1/customer/auth/verify-otp",
    tags=["Customer - Auth"],
)
app.include_router(
    send_otp.router, prefix="/api/v1/customer/auth/send-otp", tags=["Customer - Auth"]
)
app.include_router(
    refresh_token.router,
    prefix="/api/v1/customer/auth/refresh-token",
    tags=["Customer - Auth"],
)
app.include_router(
    reset_password.router,
    prefix="/api/v1/customer/auth/password",
    tags=["Customer - Auth"],
)
app.include_router(
    change_password.router,
    prefix="/api/v1/customer/auth/change-password",
    tags=["Customer - Auth"],
)


app.include_router(
    cart.router, prefix="/api/v1/customer/cart", tags=["Customer - Cart"]
)
app.include_router(
    addresses.router, prefix="/api/v1/customer/addresses", tags=["Customer - Address"]
)
app.include_router(
    wishlist.router, prefix="/api/v1/customer/wishlist", tags=["Customer - Wishlist"]
)

app.include_router(
    notifications.router,
    prefix="/api/v1/customer/notifications",
    tags=["Customer - Notifications"],
)

app.include_router(
    orders.router, prefix="/api/v1/customer/orders", tags=["Customer - Orders"]
)
app.include_router(
    profile.router, prefix="/api/v1/customer/profile", tags=["Customer - Profile"]
)
app.include_router(
    reviews.router, prefix="/api/v1/customer/reviews", tags=["Customer - Reviews"]
)
app.include_router(
    categories.router, prefix="/api/v1/customer/category", tags=["Customer - Category"]
)
app.include_router(
    products.router, prefix="/api/v1/customer/product", tags=["Customer - Product"]
)

# ======================================================================
# Admin Routes Registration
# ======================================================================

app.include_router(
    admin_products,
    prefix="/api/v1/admin/products",
    tags=["Admin - Products"],
)
app.include_router(
    admin_categories,
    prefix="/api/v1/admin/categories",
    tags=["Admin - Categories"],
)
app.include_router(
    admin_dashboard,
    prefix="/api/v1/admin/dashboard",
    tags=["Admin - Dashboard"],
)
app.include_router(
    admin_banners,
    prefix="/api/v1/admin/banners",
    tags=["Admin - Banners"],
)
app.include_router(
    admin_orders,
    prefix="/api/v1/admin/orders",
    tags=["Admin - Orders"],
)
app.include_router(
    admin_reviews,
    prefix="/api/v1/admin/reviews",
    tags=["Admin - Reviews"],
)
app.include_router(
    admin_users,
    prefix="/api/v1/admin/users",
    tags=["Admin - Users"],
)
app.include_router(
    admin_payouts,
    prefix="/api/v1/admin/payouts",
    tags=["Admin - Payouts"],
)


app.include_router(
    common_categories.router, prefix="/api/v1/categories", tags=["Common - Categories"]
)
app.include_router(
    common_banners.router, prefix="/api/v1/banners", tags=["Common - Banners"]
)
app.include_router(
    common_search.router, prefix="/api/v1/search", tags=["Common - Search"]
)
app.include_router(
    common_recommendations.router,
    prefix="/api/v1/recommendations",
    tags=["Common - Recommendations"],
)
app.include_router(
    common_webhooks.router, prefix="/api/v1/webhooks", tags=["Common - Webhooks"]
)

# ======================================================================
# Admin Routes Registration
# ======================================================================

app.include_router(
    admin_products,
    prefix="/api/v1/admin/products",
    tags=["Admin - Products"],
)
app.include_router(
    admin_categories,
    prefix="/api/v1/admin/categories",
    tags=["Admin - Categories"],
)
app.include_router(
    admin_dashboard,
    prefix="/api/v1/admin/dashboard",
    tags=["Admin - Dashboard"],
)
app.include_router(
    admin_banners,
    prefix="/api/v1/admin/banners",
    tags=["Admin - Banners"],
)
app.include_router(
    admin_orders,
    prefix="/api/v1/admin/orders",
    tags=["Admin - Orders"],
)
app.include_router(
    admin_reviews,
    prefix="/api/v1/admin/reviews",
    tags=["Admin - Reviews"],
)
app.include_router(
    admin_users,
    prefix="/api/v1/admin/users",
    tags=["Admin - Users"],
)
app.include_router(
    admin_payouts,
    prefix="/api/v1/admin/payouts",
    tags=["Admin - Payouts"],
)





if __name__ == "__main__":
    uvicorn.run("main:app", host="0.0.0.0", port=8000)
