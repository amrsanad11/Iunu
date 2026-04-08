from typing import TYPE_CHECKING, Optional
import datetime
import decimal
from sqlalchemy import DateTime, Double, Index, String, text
from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.schema import ForeignKeyConstraint
from .base import Base
if TYPE_CHECKING:
    from .wallets import Wallets


class WalletTransactions(Base):
    __tablename__ = 'wallet_transactions'
    __table_args__ = (
        ForeignKeyConstraint(['wallet_id'], ['wallets.id'],
                             ondelete='CASCADE', name='wallet_transactions_ibfk_1'),
        Index('idx_wallet_tx_wallet', 'wallet_id')
    )

    id: Mapped[str] = mapped_column(UUID(as_uuid=True), primary_key=True, server_default=text("gen_random_uuid()"))
    wallet_id: Mapped[str] = mapped_column(UUID(as_uuid=True), nullable=False)
    type: Mapped[str] = mapped_column(
        String(20), nullable=False)  # e.g., 'credit' or 'debit'
    amount: Mapped[decimal.Decimal] = mapped_column(
        Double(asdecimal=True), nullable=False)
    balance_after: Mapped[decimal.Decimal] = mapped_column(
        Double(asdecimal=True), nullable=False)
    description: Mapped[Optional[str]] = mapped_column(String(500))
    reference_id: Mapped[Optional[str]] = mapped_column(String(255))
    created_at: Mapped[Optional[datetime.datetime]] = mapped_column(
        DateTime(timezone=True), server_default=text('NOW()'))

    wallet: Mapped['Wallets'] = relationship(
        'Wallets', back_populates='wallet_transactions')
