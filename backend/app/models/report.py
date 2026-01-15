"""
Report model - Content reporting and moderation
"""
from datetime import datetime
from sqlalchemy import Column, String, DateTime, ForeignKey, Text, Enum
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
import uuid
import enum

from app.database import Base


class ReportEntityType(str, enum.Enum):
    """Types of entities that can be reported"""
    USER = "user"
    POST = "post"


class ReportStatus(str, enum.Enum):
    """Status of a report"""
    PENDING = "pending"
    REVIEWED = "reviewed"
    RESOLVED = "resolved"
    DISMISSED = "dismissed"


class ReportReason(str, enum.Enum):
    """Predefined reasons for reporting"""
    SPAM = "spam"
    HARASSMENT = "harassment"
    HATE_SPEECH = "hate_speech"
    VIOLENCE = "violence"
    SELF_HARM = "self_harm"
    IMPERSONATION = "impersonation"
    FAKE_NEWS = "fake_news"
    SEXUAL_CONTENT = "sexual_content"
    OTHER = "other"


class Report(Base):
    """Report model - represents a user report about content or users"""
    
    __tablename__ = "reports"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    reporter_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    
    # What is being reported
    reported_entity_type = Column(Enum(ReportEntityType), nullable=False)
    reported_entity_id = Column(UUID(as_uuid=True), nullable=False, index=True)
    
    # Report details
    reason = Column(Enum(ReportReason), nullable=False)
    additional_info = Column(Text, nullable=True)  # Optional user-provided details
    
    # Status tracking
    status = Column(Enum(ReportStatus), default=ReportStatus.PENDING, nullable=False, index=True)
    
    # Moderation action tracking
    reviewed_by_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="SET NULL"), nullable=True)
    reviewed_at = Column(DateTime, nullable=True)
    moderator_notes = Column(Text, nullable=True)
    
    # Timestamps
    created_at = Column(DateTime, default=datetime.utcnow, nullable=False)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow, nullable=False)
    
    # Relationships
    reporter = relationship("User", foreign_keys=[reporter_id], backref="reports_made")
    reviewer = relationship("User", foreign_keys=[reviewed_by_id], backref="reports_reviewed")
    
    def __repr__(self):
        return f"<Report(id={self.id}, type={self.reported_entity_type}, status={self.status})>"
