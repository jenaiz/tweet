"""
Mention model
"""
from sqlalchemy import Column, Integer, ForeignKey, DateTime, func, UUID
from app.database import Base


class Mention(Base):
    """Mention model - stores user mentions in posts"""
    __tablename__ = "mentions"
    
    id = Column(Integer, primary_key=True, index=True)
    post_id = Column(UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=False, index=True)
    mentioned_user_id = Column(UUID(as_uuid=True), ForeignKey("users.id", ondelete="CASCADE"), nullable=False, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), nullable=False)
    
    def __repr__(self):
        return f"<Mention post_id={self.post_id} user_id={self.mentioned_user_id}>"
