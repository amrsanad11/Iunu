from typing import TYPE_CHECKING, Optional
import datetime
from sqlalchemy import DateTime, Text, String, Enum, Index, text, Boolean
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.dialects.postgresql import INTEGER, NUMERIC
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.schema import ForeignKeyConstraint
from .base import Base
from sqlalchemy import func
if TYPE_CHECKING:
    from .addresses import Addresses
    from .carts import Carts
    from .notifications import Notifications
    from .orders import Orders
    from .products import Products
    from .wallets import Wallets
    from .orderstatushistory import OrderStatusHistory
    from .reviews import Reviews
    from .wishlists import Wishlists


class Users(Base):
    __tablename__ = 'users'
    __table_args__ = (
        Index('idx_users_apple_id', 'apple_id', unique=True),
        Index('idx_users_email', 'email', unique=True),
        Index('idx_users_facebook_id', 'facebook_id', unique=True),
        Index('idx_users_google_id', 'google_id', unique=True),
        Index('idx_users_phone', 'phone', unique=True),
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    full_name: Mapped[str] = mapped_column(String(255), nullable=False)
    role: Mapped[str] = mapped_column(Enum('customer', 'admin', name='user_role'), nullable=False, server_default=text("'customer'"))
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=text('NOW()'))
    email: Mapped[Optional[str]] = mapped_column(String(255))
    phone: Mapped[Optional[str]] = mapped_column(String(20))
    password_hash: Mapped[Optional[str]] = mapped_column(String(255))
    avatar_url: Mapped[Optional[str]] = mapped_column(String(500))
    is_active: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('TRUE'))
    is_verified: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('FALSE'))
    email_verified: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('FALSE'))
    phone_verified: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('FALSE'))
    google_id: Mapped[Optional[str]] = mapped_column(String(255))
    apple_id: Mapped[Optional[str]] = mapped_column(String(255))
    facebook_id: Mapped[Optional[str]] = mapped_column(String(255))
    otp_code: Mapped[Optional[str]] = mapped_column(String(10))
    otp_expires_at: Mapped[Optional[datetime.datetime]
                           ] = mapped_column(DateTime(timezone=True))
    refresh_token: Mapped[Optional[str]] = mapped_column(Text)
    verification_token: Mapped[Optional[str]] = mapped_column(String(255))
    reset_password_token: Mapped[Optional[str]] = mapped_column(String(255))
    reset_password_expires: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True))
    metadata_: Mapped[Optional[str]] = mapped_column('metadata', Text)
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(
        timezone=True), server_default=text('NOW()'), onupdate=datetime.datetime.utcnow)
    last_login_at: Mapped[Optional[datetime.datetime]
                          ] = mapped_column(DateTime(timezone=True))

    addresses: Mapped[list['Addresses']] = relationship(
        'Addresses', back_populates='user')
    carts: Mapped[list['Carts']] = relationship('Carts', back_populates='user')
    notifications: Mapped[list['Notifications']] = relationship(
        'Notifications', back_populates='user')
    orders: Mapped[list['Orders']] = relationship(
        'Orders', foreign_keys='[Orders.customer_id]', back_populates='customer')
    orders_: Mapped[list['Orders']] = relationship(
        'Orders', foreign_keys='[Orders.delivery_agent_id]', back_populates='delivery_agent')
    orders1: Mapped[list['Orders']] = relationship(
        'Orders', foreign_keys='[Orders.seller_id]', back_populates='seller')
    products: Mapped[list['Products']] = relationship(
        'Products', back_populates='seller')
    wallets: Mapped[list['Wallets']] = relationship(
        'Wallets', back_populates='user')
    order_status_history: Mapped[list['OrderStatusHistory']] = relationship(
        'OrderStatusHistory', back_populates='users')
    reviews: Mapped[list['Reviews']] = relationship(
        'Reviews', back_populates='user')
    wishlists: Mapped[list['Wishlists']] = relationship(
        'Wishlists', back_populates='user')
