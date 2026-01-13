"""
Google OAuth provider
"""
from google.oauth2 import id_token
from google.auth.transport import requests

from app.config import settings
from app.services.oauth.base import OAuthProvider, OAuthUserInfo


class GoogleOAuthProvider(OAuthProvider):
    """Google OAuth 2.0 provider"""
    
    @property
    def provider_name(self) -> str:
        return "google"
    
    async def verify_token(self, token: str) -> OAuthUserInfo:
        """
        Verify Google ID token
        
        Args:
            token: Google ID token from client
            
        Returns:
            OAuthUserInfo with user data
            
        Raises:
            ValueError: If token is invalid or verification fails
        """
        if not settings.GOOGLE_CLIENT_ID:
            raise ValueError("Google OAuth is not configured")
        
        try:
            # Verify the token
            idinfo = id_token.verify_oauth2_token(
                token,
                requests.Request(),
                settings.GOOGLE_CLIENT_ID
            )
            
            # Verify the issuer
            if idinfo['iss'] not in ['accounts.google.com', 'https://accounts.google.com']:
                raise ValueError('Wrong issuer.')
            
            # Extract user info
            return OAuthUserInfo(
                provider=self.provider_name,
                provider_user_id=idinfo['sub'],
                email=idinfo['email'],
                name=idinfo.get('name'),
                picture=idinfo.get('picture')
            )
            
        except ValueError as e:
            raise ValueError(f"Invalid Google token: {str(e)}")
        except Exception as e:
            raise ValueError(f"Token verification failed: {str(e)}")
