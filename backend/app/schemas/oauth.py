"""
OAuth schemas
"""
from pydantic import BaseModel, Field


class SocialAuthRequest(BaseModel):
    """Schema for social authentication request"""
    provider: str = Field(..., description="OAuth provider (google, apple, etc.)")
    token: str = Field(..., description="OAuth token from provider")
    
    class Config:
        json_schema_extra = {
            "example": {
                "provider": "google",
                "token": "eyJhbGciOiJSUzI1NiIsImtpZCI6IjU5..."
            }
        }


class SocialAuthUnlinkRequest(BaseModel):
    """Schema for unlinking social auth"""
    provider: str = Field(..., description="OAuth provider to unlink")


class SocialAuthInfo(BaseModel):
    """Schema for social auth connection info"""
    provider: str
    provider_user_id: str
    email: str
    connected_at: str
    
    class Config:
        from_attributes = True
