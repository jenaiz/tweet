"""
Post service layer
"""
import json
import logging
import uuid
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_

from app.models import Post, User, Profile, Hashtag, PostHashtag, Mention, NotificationType
from app.utils.text_parser import extract_hashtags, extract_mentions
from app.services import notification_service

logger = logging.getLogger(__name__)


class PostService:
    """Service for post operations"""
    
    @staticmethod
    def create_post(
        db: Session,
        user_id: str,
        content: str,
        media_urls: list[str] | None = None,
        reply_to_id: str | None = None
    ) -> Post:
        """
        Create a new post
        
        Args:
            db: Database session
            user_id: Author's user ID
            content: Post content
            media_urls: Optional list of media URLs
            reply_to_id: Optional ID of post being replied to
            
        Returns:
            Created post
        """
        logger.info(f"Creating post for user {user_id}", extra={
            "user_id": user_id,
            "has_media": bool(media_urls),
            "is_reply": bool(reply_to_id)
        })
        
        # Convert string IDs to UUID
        try:
            user_uuid = uuid.UUID(user_id)
            reply_uuid = uuid.UUID(reply_to_id) if reply_to_id else None
        except (ValueError, AttributeError):
            raise ValueError("Invalid UUID format")
        
        # Serialize media URLs to JSON
        media_json = json.dumps(media_urls) if media_urls else None
        
        post = Post(
            user_id=user_uuid,
            content=content,
            media_urls=media_json,
            reply_to_id=reply_uuid
        )
        
        db.add(post)
        db.flush()  # Flush to get the post ID before creating associations
        
        # If it's a reply, increment reply counter on parent post
        if reply_uuid:
            parent_post = db.query(Post).filter(Post.id == reply_uuid).first()
            if parent_post:
                parent_post.replies_count += 1
                logger.debug(f"Incremented reply count for post {reply_to_id}")
                
                # Create notification for parent post author (if not self-reply)
                if parent_post.user_id != user_uuid:
                    notification_service.create_notification(
                        db=db,
                        user_id=parent_post.user_id,
                        notification_type=NotificationType.REPLY,
                        content="replied to your post",
                        related_post_id=post.id,
                        related_user_id=user_uuid
                    )
        
        # Update user's posts count
        profile = db.query(Profile).filter(Profile.user_id == user_uuid).first()
        if profile:
            profile.posts_count += 1
            logger.debug(f"Incremented posts count for user {user_id}")
        
        # Extract and save hashtags
        hashtags = extract_hashtags(content)
        logger.debug(f"Extracted {len(hashtags)} hashtags: {hashtags}")
        for tag in hashtags:
            # Get or create hashtag
            hashtag = db.query(Hashtag).filter(Hashtag.tag == tag).first()
            if not hashtag:
                hashtag = Hashtag(tag=tag, usage_count=1)
                db.add(hashtag)
                db.flush()  # Get the ID without committing
            else:
                hashtag.usage_count += 1
            
            # Create association
            post_hashtag = PostHashtag(post_id=post.id, hashtag_id=hashtag.id)
            db.add(post_hashtag)
        
        # Extract and save mentions
        mentions = extract_mentions(content)
        for username in mentions:
            # Find user by username
            mentioned_user = db.query(User).filter(User.username == username).first()
            if mentioned_user:
                mention = Mention(post_id=post.id, mentioned_user_id=mentioned_user.id)
                db.add(mention)
                logger.debug(f"Created mention for user @{username}")
                
                # Create notification for mentioned user (if not self-mention)
                if mentioned_user.id != user_uuid:
                    notification_service.create_notification(
                        db=db,
                        user_id=mentioned_user.id,
                        notification_type=NotificationType.MENTION,
                        content="mentioned you in a post",
                        related_post_id=post.id,
                        related_user_id=user_uuid
                    )
        
        db.commit()
        db.refresh(post)
        
        logger.info(f"Post created successfully: {post.id}, hashtags: {len(hashtags)}, mentions: {len(mentions)}")
        return post
    
    @staticmethod
    def get_post_by_id(db: Session, post_id: str) -> Post | None:
        """Get post by ID (including deleted posts)"""
        try:
            post_uuid = uuid.UUID(post_id)
        except (ValueError, AttributeError):
            return None
        return db.query(Post).filter(Post.id == post_uuid).first()
    
    @staticmethod
    def get_post_with_author(db: Session, post_id: str) -> tuple[Post | None, User | None, Profile | None]:
        """
        Get post with author information
        
        Returns:
            Tuple of (Post, User, Profile) or (None, None, None)
        """
        try:
            post_uuid = uuid.UUID(post_id)
        except (ValueError, AttributeError):
            return None, None, None
            
        result = db.query(Post, User, Profile).join(
            User, Post.user_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Post.id == post_uuid,
            Post.is_deleted == False
        ).first()
        
        if not result:
            return None, None, None
        
        return result
    
    @staticmethod
    def get_user_posts(
        db: Session,
        username: str,
        page: int = 1,
        page_size: int = 20,
        include_replies: bool = True
    ) -> tuple[list[tuple[Post, User, Profile]], int]:
        """
        Get posts by user
        
        Args:
            db: Database session
            username: Username to get posts for
            page: Page number
            page_size: Results per page
            include_replies: Whether to include replies
            
        Returns:
            Tuple of (list of (Post, User, Profile) tuples, total_count)
        """
        # Get user
        user = db.query(User).filter(User.username == username).first()
        if not user:
            return [], 0
        
        # Build query
        query = db.query(Post, User, Profile).join(
            User, Post.user_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Post.user_id == user.id,
            Post.is_deleted == False
        )
        
        # Filter out replies if requested
        if not include_replies:
            query = query.filter(Post.reply_to_id == None)
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Post.created_at.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
    
    @staticmethod
    def delete_post(db: Session, post_id: str, user_id: str) -> bool:
        """
        Soft delete a post
        
        Args:
            db: Database session
            post_id: Post ID to delete (as string)
            user_id: User ID (must be post author, as string)
            
        Returns:
            True if deleted
            
        Raises:
            ValueError: If invalid UUID format
            PermissionError: If user doesn't own the post
            LookupError: If post not found
        """
        try:
            post_uuid = uuid.UUID(post_id)
            user_uuid = uuid.UUID(user_id)
        except (ValueError, AttributeError):
            raise ValueError("Invalid UUID format")
        
        # First check if post exists
        post = db.query(Post).filter(
            Post.id == post_uuid,
            Post.is_deleted == False
        ).first()
        
        if not post:
            raise LookupError("Post not found")
        
        # Check if user owns the post
        if post.user_id != user_uuid:
            raise PermissionError("You don't have permission to delete this post")
        
        post.is_deleted = True
        
        # Update user's posts count
        profile = db.query(Profile).filter(Profile.user_id == user_uuid).first()
        if profile and profile.posts_count > 0:
            profile.posts_count -= 1
        
        db.commit()
        return True
    
    @staticmethod
    def create_repost(
        db: Session,
        user_id: str,
        original_post_id: str
    ) -> Post:
        """
        Create a repost (retweet)
        
        Args:
            db: Database session
            user_id: User creating the repost
            original_post_id: ID of post to repost
            
        Returns:
            Created repost
        """
        from app.models import Profile
        
        # Convert string IDs to UUID
        try:
            user_uuid = uuid.UUID(user_id)
            original_post_uuid = uuid.UUID(original_post_id)
        except (ValueError, AttributeError):
            raise ValueError("Invalid UUID format")
        
        # Verify original post exists
        original_post = db.query(Post).filter(
            Post.id == original_post_uuid,
            Post.is_deleted == False
        ).first()
        
        if not original_post:
            raise ValueError("Original post not found")
        
        # If the post to repost is itself a repost, use the actual original
        target_post_uuid = original_post_uuid
        if original_post.repost_of_id:
            target_post_uuid = original_post.repost_of_id
        
        # Create repost - reference original post via repost_of_id
        # Content is empty for pure reposts (no quote tweet)
        repost = Post(
            user_id=user_uuid,
            content="",  # Empty content for pure repost
            repost_of_id=target_post_uuid
        )
        
        db.add(repost)
        
        # Increment repost counter on original post
        original_post.reposts_count += 1
        
        # Update user's posts count
        profile = db.query(Profile).filter(Profile.user_id == user_uuid).first()
        if profile:
            profile.posts_count += 1
        
        db.commit()
        db.refresh(repost)
        return repost
    
    @staticmethod
    def get_post_replies(
        db: Session,
        post_id: str,
        page: int = 1,
        page_size: int = 20
    ) -> tuple[list[tuple[Post, User, Profile]], int]:
        """
        Get replies to a specific post
        
        Args:
            db: Database session
            post_id: ID of the post to get replies for
            page: Page number
            page_size: Results per page
            
        Returns:
            Tuple of (list of (Post, User, Profile) tuples, total_count)
        """
        # Convert post_id to UUID
        try:
            post_uuid = uuid.UUID(post_id)
        except (ValueError, AttributeError):
            return [], 0
        
        # Build query for replies
        query = db.query(Post, User, Profile).join(
            User, Post.user_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Post.reply_to_id == post_uuid,
            Post.is_deleted == False
        )
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Post.created_at.asc()  # Oldest first for replies (chronological)
        ).offset(offset).limit(page_size).all()
        
        return results, total
    
    @staticmethod
    def delete_repost(db: Session, repost_id: str, original_post_id: str) -> None:
        """
        Delete a repost (undo retweet)
        
        Args:
            db: Database session
            repost_id: ID of the repost to delete
            original_post_id: ID of the original post
        """
        from app.models import Profile
        
        # Convert string IDs to UUID
        try:
            repost_uuid = uuid.UUID(repost_id)
            original_post_uuid = uuid.UUID(original_post_id)
        except (ValueError, AttributeError):
            return
        
        # Get repost
        repost = db.query(Post).filter(Post.id == repost_uuid).first()
        if not repost:
            return
        
        # Mark as deleted
        repost.is_deleted = True
        
        # Decrement reposts count on original post
        original_post = db.query(Post).filter(Post.id == original_post_uuid).first()
        if original_post and original_post.reposts_count > 0:
            original_post.reposts_count -= 1
        
        # Decrement user's posts count
        profile = db.query(Profile).filter(Profile.user_id == repost.user_id).first()
        if profile and profile.posts_count > 0:
            profile.posts_count -= 1
        
        db.commit()
