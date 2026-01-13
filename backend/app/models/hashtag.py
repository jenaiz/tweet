"""
Hashtag model
"""
from sqlalchemy import Column, String, Integer, DateTime, func
from app.database import Base


class Hashtag(Base):
    """Hashtag model - stores unique hashtags"""
    __tablename__ = "hashtags"
    
    id = Column(Integer, primary_key=True, index=True)
    tag = Column(String(100), unique=True, nullable=False, index=True)  # without #
    usage_count = Column(Integer, default=0, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    updated_at = Column(DateTime(timezone=True), server_default=func.now(), onupdate=func.now(), nullable=False)
    
    def __repr__(self):
        return f"<Hashtag #{self.tag} ({self.usage_count} uses)>"
