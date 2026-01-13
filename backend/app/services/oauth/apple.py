"""
Apple OAuth provider
"""
import jwt
import time
from typing import Dict

from app.config import settings
from app.services.oauth.base import OAuthProvider, OAuthUserInfo


class AppleOAuthProvider(OAuthProvider):
    """Apple Sign In provider"""
    
    @property
    def provider_name(self) -> str:
        return "apple"
    
    async def verify_token(self, token: str) -> OAuthUserInfo:
        """
        Verify Apple ID token
        
        Args:
            token: Apple ID token from client
            
        Returns:
            OAuthUserInfo with user data
            
        Raises:
            ValueError: If token is invalid or verification fails
        """
        if not settings.APPLE_CLIENT_ID:
            raise ValueError("Apple OAuth is not configured")
        
        try:
            # Decode token without verification first to get header
            unverified_header = jwt.get_unverified_header(token)
            
            # In production, you would:
            # 1. Fetch Apple's public keys from https://appleid.apple.com/auth/keys
            # 2. Select the key matching the 'kid' in the token header
            # 3. Verify the signature using that key
            
            # For now, decode without verification (NOT PRODUCTION READY)
            # This is just a placeholder - you MUST implement proper verification
            decoded = jwt.decode(
                token,
                options={"verify_signature": False},
                audience=settings.APPLE_CLIENT_ID
            )
            
            # Verify issuer
            if decoded.get('iss') != 'https://appleid.apple.com':
                raise ValueError('Invalid issuer')
            
            # Verify expiration
            if decoded.get('exp', 0) < time.time():
                raise ValueError('Token expired')
            
            # Extract user info
            # Note: Apple provides minimal info
            return OAuthUserInfo(
                provider=self.provider_name,
                provider_user_id=decoded['sub'],
                email=decoded.get('email', ''),
                name=None,  # Apple doesn't provide name in token
                picture=None
            )
            
        except jwt.InvalidTokenError as e:
            raise ValueError(f"Invalid Apple token: {str(e)}")
        except Exception as e:
            raise ValueError(f"Token verification failed: {str(e)}")
