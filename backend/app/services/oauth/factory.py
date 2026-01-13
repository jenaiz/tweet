"""
OAuth provider factory
"""
from typing import Dict, Type

from app.services.oauth.base import OAuthProvider
from app.services.oauth.google import GoogleOAuthProvider
from app.services.oauth.apple import AppleOAuthProvider


class OAuthProviderFactory:
    """Factory for creating OAuth providers"""
    
    _providers: Dict[str, Type[OAuthProvider]] = {
        "google": GoogleOAuthProvider,
        "apple": AppleOAuthProvider,
    }
    
    @classmethod
    def get_provider(cls, provider_name: str) -> OAuthProvider:
        """
        Get an OAuth provider instance
        
        Args:
            provider_name: Name of the provider (e.g., 'google', 'apple')
            
        Returns:
            Instance of the OAuth provider
            
        Raises:
            ValueError: If provider is not supported
        """
        provider_class = cls._providers.get(provider_name.lower())
        
        if not provider_class:
            supported = ", ".join(cls._providers.keys())
            raise ValueError(
                f"Unsupported OAuth provider: {provider_name}. "
                f"Supported providers: {supported}"
            )
        
        return provider_class()
    
    @classmethod
    def get_supported_providers(cls) -> list[str]:
        """Get list of supported provider names"""
        return list(cls._providers.keys())
