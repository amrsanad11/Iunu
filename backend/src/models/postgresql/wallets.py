from typing import TYPE_CHECKING, Optional
import datetime
import decimal
from sqlalchemy import DateTime, Double, Index, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.schema import ForeignKeyConstraint
from .base import Base
if TYPE_CHECKING:
    from .users import Users
    from .wallettransactions import WalletTransactions


class Wallets(Base):
    __tablename__ = 'wallets'
    __table_args__ = (
        ForeignKeyConstraint(['user_id'], ['users.id'],
                             ondelete='CASCADE', name='wallets_ibfk_1'),
        Index('idx_wallet_user', 'user_id', unique=True)
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    user_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    balance: Mapped[Optional[decimal.Decimal]] = mapped_column(
        Double(asdecimal=True), server_default=text('0'))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))
    updated_at: Mapped[Optional[datetime.datetime]] = mapped_column(DateTime(
        timezone=True), server_default=text('NOW()'), onupdate=datetime.datetime.utcnow)

    user: Mapped['Users'] = relationship('Users', back_populates='wallets')
    wallet_transactions: Mapped[list['WalletTransactions']] = relationship(
        'WalletTransactions', back_populates='wallet')
