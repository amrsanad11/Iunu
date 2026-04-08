from typing import TYPE_CHECKING, Optional
import datetime
from sqlalchemy import DateTime, String, Text, Boolean, ForeignKeyConstraint, Index, text
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base
if TYPE_CHECKING:
    from .users import Users


class Notifications(Base):
    __tablename__ = 'notifications'
    __table_args__ = (
        ForeignKeyConstraint(['user_id'], ['users.id'],
                             ondelete='CASCADE', name='notifications_ibfk_1'),
        Index('idx_notify_user', 'user_id')
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    user_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    body: Mapped[str] = mapped_column(Text, nullable=False)
    type: Mapped[Optional[str]] = mapped_column(String(50))
    data: Mapped[Optional[str]] = mapped_column(Text)  # LONGTEXT -> Text
    is_read: Mapped[Optional[bool]] = mapped_column(
        Boolean, server_default=text('FALSE'))
    read_at: Mapped[Optional[datetime.datetime]
                    ] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))

    user: Mapped['Users'] = relationship(
        'Users', back_populates='notifications')
