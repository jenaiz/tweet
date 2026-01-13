"""
Schemas package
"""
from app.schemas.auth import UserRegister, UserLogin, Token, TokenRefresh, UserResponse
from app.schemas.oauth import SocialAuthRequest, SocialAuthUnlinkRequest, SocialAuthInfo
from app.schemas.user import UserProfileResponse, UserProfileUpdate, UserSearchResult, UserSearchResponse

__all__ = [
    "UserRegister",
    "UserLogin",
    "Token",
    "TokenRefresh",
    "UserResponse",
    "SocialAuthRequest",
    "SocialAuthUnlinkRequest",
    "SocialAuthInfo",
    "UserProfileResponse",
    "UserProfileUpdate",
    "UserSearchResult",
    "UserSearchResponse",
]
