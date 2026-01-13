"""
Hashtag schemas
"""
from pydantic import BaseModel, Field
from datetime import datetime


class HashtagResponse(BaseModel):
    """Hashtag response schema"""
    id: int
    tag: str = Field(..., description="Hashtag without # symbol")
    usage_count: int = Field(default=0, description="Number of times this hashtag has been used")
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True
