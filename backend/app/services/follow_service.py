"""
Follow service layer
"""
import uuid
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, exists

from app.models import Follow, User, Profile, NotificationType
from app.services import notification_service


class FollowService:
    """Service for follow operations"""
    
    @staticmethod
    def follow_user(db: Session, follower_id: str, followed_username: str) -> tuple[bool, str]:
        """
        Follow a user
        
        Args:
            db: Database session
            follower_id: ID of user doing the following (as string)
            followed_username: Username to follow
            
        Returns:
            Tuple of (success: bool, message: str)
        """
        # Convert follower_id to UUID
        try:
            follower_uuid = uuid.UUID(follower_id)
        except (ValueError, AttributeError):
            return False, "Invalid user ID"
        
        # Get followed user
        followed_user = db.query(User).filter(User.username == followed_username).first()
        
        if not followed_user:
            return False, f"User @{followed_username} not found"
        
        if not followed_user.is_active:
            return False, "User is not active"
        
        # Can't follow yourself
        if followed_user.id == follower_uuid:
            return False, "You cannot follow yourself"
        
        # Check if already following
        existing = db.query(Follow).filter(
            Follow.follower_id == follower_uuid,
            Follow.followed_id == followed_user.id
        ).first()
        
        if existing:
            return False, f"Already following @{followed_username}"
        
        # Create follow relationship
        follow = Follow(
            follower_id=follower_uuid,
            followed_id=followed_user.id
        )
        db.add(follow)
        
        # Update counters
        follower_profile = db.query(Profile).filter(Profile.user_id == follower_uuid).first()
        followed_profile = db.query(Profile).filter(Profile.user_id == followed_user.id).first()
        
        if follower_profile:
            follower_profile.following_count += 1
        if followed_profile:
            followed_profile.followers_count += 1
        
        # Create notification for followed user
        notification_service.create_notification(
            db=db,
            user_id=followed_user.id,
            notification_type=NotificationType.FOLLOW,
            content="started following you",
            related_user_id=follower_uuid
        )
        
        db.commit()
        return True, f"Successfully followed @{followed_username}"
    
    @staticmethod
    def unfollow_user(db: Session, follower_id: str, followed_username: str) -> tuple[bool, str]:
        """
        Unfollow a user
        
        Args:
            db: Database session
            follower_id: ID of user doing the unfollowing (as string)
            followed_username: Username to unfollow
            
        Returns:
            Tuple of (success: bool, message: str)
        """
        # Convert follower_id to UUID
        try:
            follower_uuid = uuid.UUID(follower_id)
        except (ValueError, AttributeError):
            return False, "Invalid user ID"
        
        # Get followed user
        followed_user = db.query(User).filter(User.username == followed_username).first()
        
        if not followed_user:
            return False, f"User @{followed_username} not found"
        
        # Check if following
        follow = db.query(Follow).filter(
            Follow.follower_id == follower_uuid,
            Follow.followed_id == followed_user.id
        ).first()
        
        if not follow:
            return False, f"Not following @{followed_username}"
        
        # Remove follow relationship
        db.delete(follow)
        
        # Update counters
        follower_profile = db.query(Profile).filter(Profile.user_id == follower_uuid).first()
        followed_profile = db.query(Profile).filter(Profile.user_id == followed_user.id).first()
        
        if follower_profile and follower_profile.following_count > 0:
            follower_profile.following_count -= 1
        if followed_profile and followed_profile.followers_count > 0:
            followed_profile.followers_count -= 1
        
        db.commit()
        return True, f"Successfully unfollowed @{followed_username}"
    
    @staticmethod
    def is_following(db: Session, follower_id: str, followed_id: str) -> bool:
        """Check if user is following another user"""
        try:
            follower_uuid = uuid.UUID(follower_id)
            followed_uuid = uuid.UUID(followed_id)
        except (ValueError, AttributeError):
            return False
            
        return db.query(exists().where(
            and_(
                Follow.follower_id == follower_uuid,
                Follow.followed_id == followed_uuid
            )
        )).scalar()
    
    @staticmethod
    def get_followers(
        db: Session,
        username: str,
        page: int = 1,
        page_size: int = 20,
        current_user_id: str | None = None
    ) -> tuple[list[tuple[User, Profile]], int]:
        """
        Get list of users following the specified user
        
        Args:
            db: Database session
            username: Username to get followers for
            page: Page number
            page_size: Results per page
            current_user_id: Optional ID of current user (to check if they follow each follower)
            
        Returns:
            Tuple of (list of (User, Profile) tuples, total_count)
        """
        # Get user
        user = db.query(User).filter(User.username == username).first()
        if not user:
            return [], 0
        
        # Build query
        query = db.query(User, Profile).join(
            Follow, Follow.follower_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Follow.followed_id == user.id,
            User.is_active == True
        )
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Follow.created_at.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
    
    @staticmethod
    def get_following(
        db: Session,
        username: str,
        page: int = 1,
        page_size: int = 20,
        current_user_id: str | None = None
    ) -> tuple[list[tuple[User, Profile]], int]:
        """
        Get list of users that the specified user is following
        
        Args:
            db: Database session
            username: Username to get following for
            page: Page number
            page_size: Results per page
            current_user_id: Optional ID of current user (to check if they follow each user)
            
        Returns:
            Tuple of (list of (User, Profile) tuples, total_count)
        """
        # Get user
        user = db.query(User).filter(User.username == username).first()
        if not user:
            return [], 0
        
        # Build query
        query = db.query(User, Profile).join(
            Follow, Follow.followed_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Follow.follower_id == user.id,
            User.is_active == True
        )
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Follow.created_at.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
