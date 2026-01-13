"""
OAuth endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User, Profile, SocialAuth
from app.schemas.auth import Token, UserResponse
from app.schemas.oauth import SocialAuthRequest, SocialAuthUnlinkRequest, SocialAuthInfo
from app.services.oauth import OAuthProviderFactory
from app.utils import create_access_token, create_refresh_token
from app.dependencies import get_current_user

router = APIRouter(prefix="/auth", tags=["OAuth"])


@router.post("/social", response_model=Token, status_code=status.HTTP_200_OK)
async def social_login(
    auth_request: SocialAuthRequest,
    db: Session = Depends(get_db)
):
    """
    Authenticate with OAuth provider (Google, Apple, etc.)
    
    - **provider**: OAuth provider name (google, apple)
    - **token**: OAuth token from the provider
    
    Returns JWT tokens for the application.
    Creates new user if first time, or links to existing user.
    """
    try:
        # Get the appropriate OAuth provider
        oauth_provider = OAuthProviderFactory.get_provider(auth_request.provider)
        
        # Verify token and get user info
        user_info = await oauth_provider.verify_token(auth_request.token)
        
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(e)
        )
    
    # Check if this OAuth account is already linked
    social_auth = db.query(SocialAuth).filter(
        SocialAuth.provider == user_info.provider,
        SocialAuth.provider_user_id == user_info.provider_user_id
    ).first()
    
    if social_auth:
        # User already exists with this OAuth account
        user = db.query(User).filter(User.id == social_auth.user_id).first()
        
        if not user or not user.is_active:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Account is inactive"
            )
    else:
        # Check if user exists with this email
        user = db.query(User).filter(User.email == user_info.email).first()
        
        if user:
            # Link OAuth to existing user
            if not user.is_active:
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail="Account is inactive"
                )
        else:
            # Create new user
            # Generate unique username from email or name
            base_username = user_info.email.split('@')[0]
            username = base_username
            counter = 1
            
            while db.query(User).filter(User.username == username).first():
                username = f"{base_username}{counter}"
                counter += 1
            
            user = User(
                email=user_info.email,
                username=username,
                auth_provider=user_info.provider,
                provider_id=user_info.provider_user_id,
                is_active=True,
                is_verified=True  # OAuth emails are verified
            )
            db.add(user)
            db.flush()
            
            # Create profile
            display_name = user_info.name or username
            profile = Profile(
                user_id=user.id,
                display_name=display_name,
                avatar_url=user_info.picture
            )
            db.add(profile)
        
        # Create or update social auth record
        new_social_auth = SocialAuth(
            user_id=user.id,
            provider=user_info.provider,
            provider_user_id=user_info.provider_user_id,
            access_token=auth_request.token[:500] if len(auth_request.token) > 500 else auth_request.token
        )
        db.add(new_social_auth)
        db.commit()
    
    # Create JWT tokens
    token_data = {"sub": str(user.id), "email": user.email, "username": user.username}
    access_token = create_access_token(token_data)
    refresh_token = create_refresh_token(token_data)
    
    return Token(
        access_token=access_token,
        refresh_token=refresh_token,
        token_type="bearer"
    )


@router.get("/social/connections", response_model=list[SocialAuthInfo])
async def list_social_connections(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    List all OAuth connections for current user
    """
    connections = db.query(SocialAuth).filter(
        SocialAuth.user_id == current_user.id
    ).all()
    
    return [
        SocialAuthInfo(
            provider=conn.provider,
            provider_user_id=conn.provider_user_id,
            email=current_user.email,
            connected_at=conn.created_at.isoformat()
        )
        for conn in connections
    ]


@router.delete("/social/unlink", status_code=status.HTTP_204_NO_CONTENT)
async def unlink_social_account(
    unlink_request: SocialAuthUnlinkRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Unlink an OAuth provider from current user account
    
    Note: Cannot unlink if it's the only authentication method
    """
    # Check if user has a password (email auth)
    has_password = current_user.password_hash is not None
    
    # Count social auth connections
    social_auth_count = db.query(SocialAuth).filter(
        SocialAuth.user_id == current_user.id
    ).count()
    
    # Prevent removing last auth method
    if not has_password and social_auth_count <= 1:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot unlink the only authentication method. Set a password first."
        )
    
    # Find and delete the connection
    social_auth = db.query(SocialAuth).filter(
        SocialAuth.user_id == current_user.id,
        SocialAuth.provider == unlink_request.provider
    ).first()
    
    if not social_auth:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"No {unlink_request.provider} account linked"
        )
    
    db.delete(social_auth)
    db.commit()
    
    return None


@router.get("/social/providers")
async def list_oauth_providers():
    """
    List all supported OAuth providers
    """
    return {
        "providers": OAuthProviderFactory.get_supported_providers()
    }
