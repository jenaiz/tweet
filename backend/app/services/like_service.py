"""
Like service
"""
from sqlalchemy.orm import Session
from sqlalchemy import and_
from uuid import UUID

from app.models import Like, Post, NotificationType
from app.services import notification_service


class LikeService:
    """Service for handling likes on posts"""

    @staticmethod
    def like_post(db: Session, user_id: str, post_id: str) -> bool:
        """
        Like a post
        
        Args:
            db: Database session
            user_id: User ID liking the post
            post_id: Post ID to like
            
        Returns:
            True if like was created, False if already liked
        """
        # Check if already liked
        existing = db.query(Like).filter(
            and_(
                Like.user_id == UUID(user_id),
                Like.post_id == UUID(post_id)
            )
        ).first()
        
        if existing:
            return False
        
        # Create like
        like = Like(
            user_id=UUID(user_id),
            post_id=UUID(post_id)
        )
        db.add(like)
        
        # Update post likes_count
        post = db.query(Post).filter(Post.id == UUID(post_id)).first()
        if post:
            post.likes_count += 1
            
            # Create notification for post author (if not self-like)
            if post.user_id != UUID(user_id):
                notification_service.create_notification(
                    db=db,
                    user_id=post.user_id,
                    notification_type=NotificationType.LIKE,
                    content="liked your post",
                    related_post_id=post.id,
                    related_user_id=UUID(user_id)
                )
        
        db.commit()
        return True

    @staticmethod
    def unlike_post(db: Session, user_id: str, post_id: str) -> bool:
        """
        Unlike a post
        
        Args:
            db: Database session
            user_id: User ID unliking the post
            post_id: Post ID to unlike
            
        Returns:
            True if like was removed, False if not liked
        """
        # Find existing like
        like = db.query(Like).filter(
            and_(
                Like.user_id == UUID(user_id),
                Like.post_id == UUID(post_id)
            )
        ).first()
        
        if not like:
            return False
        
        # Delete like
        db.delete(like)
        
        # Update post likes_count
        post = db.query(Post).filter(Post.id == UUID(post_id)).first()
        if post and post.likes_count > 0:
            post.likes_count -= 1
        
        db.commit()
        return True

    @staticmethod
    def is_post_liked_by_user(db: Session, user_id: str, post_id: str) -> bool:
        """
        Check if a post is liked by a user
        
        Args:
            db: Database session
            user_id: User ID to check
            post_id: Post ID to check
            
        Returns:
            True if post is liked by user
        """
        like = db.query(Like).filter(
            and_(
                Like.user_id == UUID(user_id),
                Like.post_id == UUID(post_id)
            )
        ).first()
        
        return like is not None

    @staticmethod
    def get_post_likes_status(db: Session, user_id: str, post_ids: list[str]) -> dict[str, bool]:
        """
        Get like status for multiple posts
        
        Args:
            db: Database session
            user_id: User ID to check
            post_ids: List of post IDs to check
            
        Returns:
            Dictionary mapping post_id to is_liked status
        """
        likes = db.query(Like.post_id).filter(
            and_(
                Like.user_id == UUID(user_id),
                Like.post_id.in_([UUID(pid) for pid in post_ids])
            )
        ).all()
        
        liked_post_ids = {str(like.post_id) for like in likes}
        
        return {post_id: (post_id in liked_post_ids) for post_id in post_ids}
