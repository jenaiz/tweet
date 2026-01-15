"""
Mute model - User muting functionality
"""
from datetime import datetime
from sqlalchemy import Column, DateTime, ForeignKey, UniqueConstraint
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
import uuid

from app.database import Base


class Mute(Base):
    """Mute model - represents a user muting another user"""
    
    __tablename__ = "mutes"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    muter_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    muted_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    
    # Relationships
    muter = relationship("User", foreign_keys=[muter_id], backref="mutes_given")
    muted = relationship("User", foreign_keys=[muted_id], backref="mutes_received")
    
    # Constraints
    __table_args__ = (
        UniqueConstraint('muter_id', 'muted_id', name='unique_mute'),
    )
    
    def __repr__(self):
        return f"<Mute(muter_id={self.muter_id}, muted_id={self.muted_id})>"
