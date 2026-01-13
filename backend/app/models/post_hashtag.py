"""
PostHashtag association model (many-to-many relationship)
"""
from sqlalchemy import Column, Integer, ForeignKey, UUID
from app.database import Base


class PostHashtag(Base):
    """Association table for posts and hashtags"""
    __tablename__ = "post_hashtags"
    
    id = Column(Integer, primary_key=True, index=True)
    post_id = Column(UUID(as_uuid=True), ForeignKey("posts.id", ondelete="CASCADE"), nullable=False, index=True)
    hashtag_id = Column(Integer, ForeignKey("hashtags.id", ondelete="CASCADE"), nullable=False, index=True)
    
    def __repr__(self):
        return f"<PostHashtag post_id={self.post_id} hashtag_id={self.hashtag_id}>"
