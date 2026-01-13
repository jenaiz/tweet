"""
Search schemas
"""
from pydantic import BaseModel, Field
from typing import List, Optional
from datetime import datetime
from app.schemas.post import PostResponse
from app.schemas.user import UserResponse
from app.schemas.hashtag import HashtagResponse


class SearchResultsResponse(BaseModel):
    """Combined search results"""
    posts: List[PostResponse] = Field(default_factory=list)
    users: List[UserResponse] = Field(default_factory=list)
    hashtags: List[HashtagResponse] = Field(default_factory=list)
    total_results: int = Field(default=0)
    query: str
    
    class Config:
        from_attributes = True


class PostSearchResponse(BaseModel):
    """Posts search results"""
    posts: List[PostResponse]
    total: int
    page: int
    page_size: int
    has_more: bool
    
    class Config:
        from_attributes = True


class UserSearchResponse(BaseModel):
    """Users search results"""
    users: List[UserResponse]
    total: int
    page: int
    page_size: int
    has_more: bool
    
    class Config:
        from_attributes = True


class HashtagSearchResponse(BaseModel):
    """Hashtags search results"""
    hashtags: List[HashtagResponse]
    total: int
    page: int
    page_size: int
    has_more: bool
    
    class Config:
        from_attributes = True


class TrendingHashtagsResponse(BaseModel):
    """Trending hashtags response"""
    hashtags: List[HashtagResponse]
    timestamp: datetime = Field(default_factory=datetime.utcnow)
    
    class Config:
        from_attributes = True


class TrendingPostsResponse(BaseModel):
    """Trending posts response"""
    posts: List[PostResponse]
    hours: int = Field(default=24)
    timestamp: datetime = Field(default_factory=datetime.utcnow)
    
    class Config:
        from_attributes = True
