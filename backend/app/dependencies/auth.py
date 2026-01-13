"""
Authentication dependencies
"""
import uuid
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from jose import JWTError

from app.database import get_db
from app.models import User
from app.utils import decode_token

# HTTP Bearer token scheme
security = HTTPBearer()


async def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(security),
    db: Session = Depends(get_db)
) -> User:
    """
    Get current authenticated user from JWT token
    
    Args:
        credentials: Bearer token from Authorization header
        db: Database session
        
    Returns:
        Current authenticated user
        
    Raises:
        HTTPException: If token is invalid or user not found
    """
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    
    try:
        # Decode token
        token = credentials.credentials
        payload = decode_token(token)
        
        # Verify it's an access token
        if payload.get("type") != "access":
            raise credentials_exception
        
        # Get user ID from token
        user_id_str: str = payload.get("sub")
        if user_id_str is None:
            raise credentials_exception
        
        # Convert string to UUID for database query
        try:
            user_id = uuid.UUID(user_id_str)
        except (ValueError, AttributeError):
            raise credentials_exception
            
    except JWTError:
        raise credentials_exception
    
    # Get user from database
    user = db.query(User).filter(User.id == user_id).first()
    if user is None:
        raise credentials_exception
    
    # Check if user is active
    if not user.is_active:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Inactive user"
        )
    
    return user


async def get_current_active_user(
    current_user: User = Depends(get_current_user)
) -> User:
    """
    Get current active user (alias for get_current_user)
    
    This is kept for semantic clarity when protecting routes
    """
    return current_user


async def get_current_user_optional(
    db: Session = Depends(get_db),
    credentials: HTTPAuthorizationCredentials | None = Depends(HTTPBearer(auto_error=False))
) -> User | None:
    """
    Get current user if authenticated, otherwise return None
    
    This is useful for endpoints that work differently for authenticated vs anonymous users,
    like showing whether the current user liked a post.
    
    Args:
        credentials: Optional bearer token
        db: Database session
        
    Returns:
        Current user if authenticated, None otherwise
    """
    if not credentials:
        return None
    
    try:
        # Decode token
        token = credentials.credentials
        payload = decode_token(token)
        
        # Verify it's an access token
        if payload.get("type") != "access":
            return None
        
        # Get user ID from token
        user_id_str: str = payload.get("sub")
        if user_id_str is None:
            return None
        
        # Convert string to UUID
        try:
            user_id = uuid.UUID(user_id_str)
        except (ValueError, AttributeError):
            return None
            
    except JWTError:
        return None
    
    # Get user from database
    user = db.query(User).filter(User.id == user_id).first()
    if user is None or not user.is_active:
        return None
    
    return user
