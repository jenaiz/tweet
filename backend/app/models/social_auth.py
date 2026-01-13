"""
Social Auth model for OAuth2 providers
"""
from datetime import datetime
from sqlalchemy import Column, String, DateTime, ForeignKey, UniqueConstraint
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
import uuid

from app.database import Base


class SocialAuth(Base):
    """Social authentication model for linking OAuth providers to users"""
    
    __tablename__ = "social_auths"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False)
    
    # Provider info (generic for extensibility)
    provider = Column(String(50), nullable=False)  # google, apple, facebook, twitter, github, etc.
    provider_user_id = Column(String(255), nullable=False)  # User ID from provider
    
    # Tokens (optional, depending on provider and use case)
    access_token = Column(String(500), nullable=True)
    refresh_token = Column(String(500), nullable=True)
    expires_at = Column(DateTime, nullable=True)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)
    
    # Relationships
    user = relationship("User", back_populates="social_auths")
    
    # Constraints: one provider account can only be linked to one user
    __table_args__ = (
        UniqueConstraint("provider", "provider_user_id", name="uq_provider_user"),
    )
    
    def __repr__(self):
        return f"<SocialAuth(user_id={self.user_id}, provider={self.provider})>"
