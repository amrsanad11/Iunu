from typing import TYPE_CHECKING, Optional
import datetime
import decimal
from sqlalchemy import DateTime, String, Text, Numeric, Enum, ForeignKeyConstraint, Index, text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base
from sqlalchemy.dialects.postgresql import JSONB
if TYPE_CHECKING:
    from .users import Users
    from .orderstatushistory import OrderStatusHistory
    from .reviews import Reviews

class Orders(Base):
    __tablename__ = 'orders'
    __table_args__ = (
        ForeignKeyConstraint(
            ['customer_id'], ['users.id'], name='orders_ibfk_1'),
        ForeignKeyConstraint(['delivery_agent_id'], [
                             'users.id'], name='orders_ibfk_3'),
        ForeignKeyConstraint(['seller_id'], ['users.id'],
                             name='orders_ibfk_2'),
        Index('idx_orders_customer', 'customer_id'),
        Index('idx_orders_delivery_agent', 'delivery_agent_id'),
        Index('idx_orders_seller', 'seller_id'),
        Index('order_number', 'order_number', unique=True)
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    order_number: Mapped[str] = mapped_column(String(50), nullable=False)
    customer_id: Mapped[str] = mapped_column(
        UUID(as_uuid=True), nullable=False)
    status: Mapped[str] = mapped_column(
        Enum('pending', 'confirmed', 'processing', 'shipped', 'out_for_delivery',
             'delivered', 'cancelled', 'refunded', name='order_status'),
        nullable=False,
        server_default=text("'pending'")
    )
    payment_method: Mapped[str] = mapped_column(
        Enum('paymob', 'cod', 'stripe', 'tabby', 'tamara', 'hyperpay',
             'paytabs', 'fawry', 'wallet', name='payment_method'),
        nullable=False
    )
    items: Mapped[JSONB] = mapped_column(JSONB, nullable=False)
    subtotal: Mapped[decimal.Decimal] = mapped_column(
        Numeric(asdecimal=True), nullable=False)
    total_amount: Mapped[decimal.Decimal] = mapped_column(
        Numeric(asdecimal=True), nullable=False)
    shipping_address: Mapped[JSONB] = mapped_column(JSONB, nullable=False)
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=text('NOW()'))
    seller_id: Mapped[Optional[str]] = mapped_column(UUID(as_uuid=True))
    delivery_agent_id: Mapped[Optional[str]
                              ] = mapped_column(UUID(as_uuid=True))
    payment_status: Mapped[Optional[str]] = mapped_column(
        Enum('pending', 'paid', 'failed', 'refunded',
             'partially_refunded', name='payment_status'),
        server_default=text("'pending'")
    )
    discount_amount: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Numeric(asdecimal=True), server_default=text('0'))
    tax_amount: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Numeric(asdecimal=True), server_default=text('0'))
    shipping_cost: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Numeric(asdecimal=True), server_default=text('0'))
    coupon_code: Mapped[Optional[str]] = mapped_column(String(50))
    coupon_discount: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Numeric(asdecimal=True), server_default=text('0'))
    billing_address: Mapped[Optional[str]] = mapped_column(Text)
    estimated_delivery_date: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True))
    delivered_at: Mapped[Optional[datetime.datetime]
                         ] = mapped_column(DateTime(timezone=True))
    delivery_otp: Mapped[Optional[str]] = mapped_column(String(10))
    delivery_proof: Mapped[Optional[str]] = mapped_column(Text)
    tracking_number: Mapped[Optional[str]] = mapped_column(String(100))
    tracking_url: Mapped[Optional[str]] = mapped_column(String(500))
    payment_transaction_id: Mapped[Optional[str]] = mapped_column(String(255))
    payment_details: Mapped[Optional[str]] = mapped_column(Text)
    customer_notes: Mapped[Optional[str]] = mapped_column(Text)
    admin_notes: Mapped[Optional[str]] = mapped_column(Text)
    metadata_: Mapped[Optional[str]] = mapped_column('metadata', Text)
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    confirmed_at: Mapped[Optional[datetime.datetime]
                         ] = mapped_column(DateTime(timezone=True))
    shipped_at: Mapped[Optional[datetime.datetime]
                       ] = mapped_column(DateTime(timezone=True))
    cancelled_at: Mapped[Optional[datetime.datetime]
                         ] = mapped_column(DateTime(timezone=True))

    customer: Mapped['Users'] = relationship(
        'Users', foreign_keys=[customer_id], back_populates='orders')
    delivery_agent: Mapped[Optional['Users']] = relationship(
        'Users', foreign_keys=[delivery_agent_id], back_populates='orders_')
    seller: Mapped[Optional['Users']] = relationship(
        'Users', foreign_keys=[seller_id], back_populates='orders1')
    order_status_history: Mapped[list['OrderStatusHistory']] = relationship(
        'OrderStatusHistory', back_populates='order')
    reviews: Mapped[list['Reviews']] = relationship(
        'Reviews', back_populates='order')
