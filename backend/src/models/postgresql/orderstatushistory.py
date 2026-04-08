from typing import TYPE_CHECKING, Optional
import datetime
from sqlalchemy import DateTime, Text, Enum, ForeignKeyConstraint, Index, text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base
if TYPE_CHECKING:
    from .users import Users
    from .orders import Orders


class OrderStatusHistory(Base):
    __tablename__ = 'order_status_history'
    __table_args__ = (
        ForeignKeyConstraint(['changed_by'], ['users.id'],
                             name='order_status_history_ibfk_2'),
        ForeignKeyConstraint(['order_id'], ['orders.id'],
                             name='order_status_history_ibfk_1'),
        Index('idx_history_changed_by', 'changed_by'),
        Index('idx_history_order', 'order_id')
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    order_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    status: Mapped[str] = mapped_column(
        Enum(
            'pending', 'confirmed', 'processing', 'shipped', 'out_for_delivery',
            'delivered', 'cancelled', 'refunded',
            name='order_status_history_enum'
        ),
        nullable=False
    )
    created_at: Mapped[datetime.datetime] = mapped_column(
        DateTime(timezone=True), nullable=False, server_default=text('NOW()'))
    notes: Mapped[Optional[str]] = mapped_column(Text)
    changed_by: Mapped[Optional[str]] = mapped_column(UUID(as_uuid=True))

    users: Mapped[Optional['Users']] = relationship(
        'Users', back_populates='order_status_history')
    order: Mapped['Orders'] = relationship(
        'Orders', back_populates='order_status_history')
