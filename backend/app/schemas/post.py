"""
Post schemas
"""
from pydantic import BaseModel, Field, model_validator
from datetime import datetime


class PostCreate(BaseModel):
    """Schema for creating a post"""
    content: str = Field("", min_length=0, max_length=280, description="Post content (max 280 chars)")
    media_urls: list[str] | None = Field(None, max_length=4, description="Media URLs (max 4)")
    reply_to_id: str | None = Field(None, description="ID of post being replied to")
    
    @model_validator(mode='after')
    def validate_content_or_media(self):
        # Require either content or media_urls
        if not self.content.strip() and not self.media_urls:
            raise ValueError('Post must have either content or media')
        return self
    
    class Config:
        json_schema_extra = {
            "example": {
                "content": "Just setting up my Twitter clone! 🚀",
                "media_urls": ["https://example.com/image.jpg"]
            }
        }


class PostResponse(BaseModel):
    """Schema for post response"""
    id: str
    user_id: str
    content: str
    media_urls: list[str] | None
    reply_to_id: str | None
    repost_of_id: str | None
    likes_count: int
    reposts_count: int
    replies_count: int
    views_count: int
    created_at: datetime
    updated_at: datetime
    
    # Author info (embedded)
    author_username: str
    author_display_name: str
    author_avatar_url: str | None
    author_is_verified: bool
    
    # Interaction info
    is_liked_by_user: bool = False
    
    # Reposted post (if this is a repost)
    reposted_post: 'PostResponse | None' = None
    
    class Config:
        from_attributes = True


class PostListResponse(BaseModel):
    """Schema for list of posts with pagination"""
    posts: list[PostResponse]
    total: int
    page: int
    page_size: int
    has_more: bool


class RepostCreate(BaseModel):
    """Schema for creating a repost (retweet)"""
    post_id: str = Field(..., description="ID of post to repost")
    comment: str | None = Field(None, max_length=280, description="Optional comment (quote tweet)")


class ReplyCreate(BaseModel):
    """Schema for creating a reply"""
    content: str = Field(..., min_length=1, max_length=280, description="Reply content (max 280 chars)")
    media_urls: list[str] | None = Field(None, max_length=4, description="Media URLs (max 4)")
    
    class Config:
        json_schema_extra = {
            "example": {
                "content": "Great point! I totally agree 👍"
            }
        }
