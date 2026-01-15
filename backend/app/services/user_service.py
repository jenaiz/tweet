"""
User service layer
"""
import logging
from sqlalchemy.orm import Session
from sqlalchemy import or_, func

from app.models import User, Profile

logger = logging.getLogger(__name__)


class UserService:
    """Service for user operations"""
    
    @staticmethod
    def get_user_by_username(db: Session, username: str) -> tuple[User | None, Profile | None]:
        """
        Get user and profile by username
        
        Returns:
            Tuple of (User, Profile) or (None, None) if not found
        """
        logger.debug(f"Fetching user by username: {username}")
        user = db.query(User).filter(User.username == username).first()
        if not user:
            logger.warning(f"User not found: {username}")
            return None, None
        
        profile = db.query(Profile).filter(Profile.user_id == user.id).first()
        return user, profile
    
    @staticmethod
    def update_profile(db: Session, user_id: str, profile_data: dict) -> Profile:
        """
        Update user profile
        
        Args:
            db: Database session
            user_id: User ID
            profile_data: Dictionary with profile fields to update
                         Can include 'avatar_url' which will update User model
            
        Returns:
            Updated profile
        """
        logger.info(f"Updating profile for user {user_id}", extra={
            "user_id": user_id,
            "fields": list(profile_data.keys())
        })
        
        # Get user and profile
        user = db.query(User).filter(User.id == user_id).first()
        profile = db.query(Profile).filter(Profile.user_id == user_id).first()
        
        if not profile:
            # Create profile if doesn't exist (shouldn't happen normally)
            logger.warning(f"Profile not found, creating new one for user {user_id}")
            profile = Profile(user_id=user_id)
            db.add(profile)
        
        # Separate user fields from profile fields
        user_fields = {'avatar_url'}
        
        # Update user fields
        for field in user_fields:
            if field in profile_data and profile_data[field] is not None:
                setattr(user, field, profile_data[field])
        
        # Update profile fields (excluding user fields)
        for field, value in profile_data.items():
            if field not in user_fields and value is not None:
                setattr(profile, field, value)
        
        db.commit()
        db.refresh(profile)
        db.refresh(user)
        logger.info(f"Profile updated successfully for user {user_id}")
        return profile
    
    @staticmethod
    def search_users(
        db: Session,
        query: str,
        page: int = 1,
        page_size: int = 20
    ) -> tuple[list[tuple[User, Profile]], int]:
        """
        Search users by username or display name
        
        Args:
            db: Database session
            query: Search query string
            page: Page number (1-indexed)
            page_size: Number of results per page
            
        Returns:
            Tuple of (list of (User, Profile) tuples, total_count)
        """
        # Build base query
        base_query = db.query(User, Profile).join(
            Profile, User.id == Profile.user_id
        ).filter(
            User.is_active == True
        )
        
        # Add search filter
        if query:
            search_term = f"%{query}%"
            base_query = base_query.filter(
                or_(
                    User.username.ilike(search_term),
                    Profile.display_name.ilike(search_term)
                )
            )
        
        # Get total count
        total = base_query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = base_query.order_by(
            Profile.followers_count.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
