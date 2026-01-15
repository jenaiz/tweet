"""
Timeline service layer
"""
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_

from app.models import Post, User, Profile, Follow, Block, Mute


class TimelineService:
    """Service for timeline/feed operations"""
    
    @staticmethod
    def get_home_timeline(
        db: Session,
        user_id: str,
        page: int = 1,
        page_size: int = 20
    ) -> tuple[list[tuple[Post, User, Profile]], int]:
        """
        Get home timeline (posts from followed users + own posts)
        Excludes posts from blocked and muted users.
        
        Args:
            db: Database session
            user_id: Current user ID
            page: Page number
            page_size: Results per page
            
        Returns:
            Tuple of (list of (Post, User, Profile) tuples, total_count)
        """
        # Get IDs of users that current user follows
        following_ids = db.query(Follow.followed_id).filter(
            Follow.follower_id == user_id
        ).subquery()
        
        # Get IDs of blocked users (both ways)
        blocked_ids = db.query(Block.blocked_id).filter(
            Block.blocker_id == user_id
        ).union(
            db.query(Block.blocker_id).filter(Block.blocked_id == user_id)
        ).subquery()
        
        # Get IDs of muted users
        muted_ids = db.query(Mute.muted_id).filter(
            Mute.muter_id == user_id
        ).subquery()
        
        # Build query for posts from followed users + own posts
        query = db.query(Post, User, Profile).join(
            User, Post.user_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Post.is_deleted == False,
            or_(
                Post.user_id.in_(following_ids),
                Post.user_id == user_id
            ),
            # Exclude blocked users
            ~Post.user_id.in_(blocked_ids),
            # Exclude muted users
            ~Post.user_id.in_(muted_ids)
        )
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Post.created_at.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
    
    @staticmethod
    def get_discover_timeline(
        db: Session,
        user_id: str = None,
        page: int = 1,
        page_size: int = 20
    ) -> tuple[list[tuple[Post, User, Profile]], int]:
        """
        Get discover timeline (posts from all users)
        If user_id provided, excludes blocked/muted users.
        
        Args:
            db: Database session
            user_id: Optional current user ID for filtering blocked/muted
            page: Page number
            page_size: Results per page
            
        Returns:
            Tuple of (list of (Post, User, Profile) tuples, total_count)
        """
        # Build query for all posts
        query = db.query(Post, User, Profile).join(
            User, Post.user_id == User.id
        ).join(
            Profile, User.id == Profile.user_id
        ).filter(
            Post.is_deleted == False
        )
        
        # If user is authenticated, filter blocked/muted users
        if user_id:
            # Get IDs of blocked users (both ways)
            blocked_ids = db.query(Block.blocked_id).filter(
                Block.blocker_id == user_id
            ).union(
                db.query(Block.blocker_id).filter(Block.blocked_id == user_id)
            ).subquery()
            
            # Get IDs of muted users
            muted_ids = db.query(Mute.muted_id).filter(
                Mute.muter_id == user_id
            ).subquery()
            
            query = query.filter(
                ~Post.user_id.in_(blocked_ids),
                ~Post.user_id.in_(muted_ids)
            )
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Post.created_at.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
    
    @staticmethod
    def get_user_timeline(
        db: Session,
        username: str,
        page: int = 1,
        page_size: int = 20,
        include_replies: bool = True,
        include_reposts: bool = True
    ) -> tuple[list[tuple[Post, User, Profile]], int]:
        """
        Get user timeline (posts by specific user)
        
        This is similar to PostService.get_user_posts but with more filtering options.
        
        Args:
            db: Database session
            username: Username to get timeline for
            page: Page number
            page_size: Results per page
            include_replies: Include reply posts
            include_reposts: Include reposts
            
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
        
        # Apply filters
        filters = []
        if not include_replies:
            filters.append(Post.reply_to_id == None)
        if not include_reposts:
            filters.append(Post.repost_of_id == None)
        
        if filters:
            query = query.filter(and_(*filters))
        
        # Get total count
        total = query.count()
        
        # Apply pagination
        offset = (page - 1) * page_size
        results = query.order_by(
            Post.created_at.desc()
        ).offset(offset).limit(page_size).all()
        
        return results, total
