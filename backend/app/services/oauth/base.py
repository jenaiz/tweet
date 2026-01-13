"""
Base OAuth provider interface
"""
from abc import ABC, abstractmethod
from typing import Dict, Any


class OAuthUserInfo:
    """Standardized user info from OAuth provider"""
    
    def __init__(
        self,
        provider: str,
        provider_user_id: str,
        email: str,
        name: str | None = None,
        picture: str | None = None
    ):
        self.provider = provider
        self.provider_user_id = provider_user_id
        self.email = email
        self.name = name
        self.picture = picture


class OAuthProvider(ABC):
    """Base class for OAuth providers"""
    
    @property
    @abstractmethod
    def provider_name(self) -> str:
        """Return the provider name (e.g., 'google', 'apple')"""
        pass
    
    @abstractmethod
    async def verify_token(self, token: str) -> OAuthUserInfo:
        """
        Verify OAuth token and return user info
        
        Args:
            token: OAuth token (ID token for Google, authorization code for Apple)
            
        Returns:
            OAuthUserInfo with standardized user information
            
        Raises:
            ValueError: If token is invalid
        """
        pass
