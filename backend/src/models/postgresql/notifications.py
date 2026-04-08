from typing import Optional
import datetime
from sqlalchemy import CHAR, DateTime, String, Text, Boolean, ForeignKeyConstraint, Index, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from .base import Base

class Notifications(Base):
    __tablename__ = 'notifications'
    __table_args__ = (
        ForeignKeyConstraint(['user_id'], ['users.id'], ondelete='CASCADE', name='notifications_ibfk_1'),
        Index('idx_notify_user', 'user_id')
    )

    id: Mapped[str] = mapped_column(CHAR(36), primary_key=True)
    user_id: Mapped[str] = mapped_column(CHAR(36), nullable=False)
    title: Mapped[str] = mapped_column(String(255), nullable=False)
    body: Mapped[str] = mapped_column(Text, nullable=False)
    type: Mapped[Optional[str]] = mapped_column(String(50))
    data: Mapped[Optional[str]] = mapped_column(Text)  # LONGTEXT -> Text
    is_read: Mapped[Optional[bool]] = mapped_column(Boolean, server_default=text('FALSE'))
    read_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(timezone=True))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(timezone=True), server_default=text('NOW()'))

    user: Mapped['Users'] = relationship('Users', back_populates='notifications')
