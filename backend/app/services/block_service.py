"""
Block service layer - User blocking functionality
"""
import uuid
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_
from typing import Optional, List, Tuple
from datetime import datetime

from app.models import Block, User, Profile


class BlockService:
    """Service for block operations"""
    
    @staticmethod
    def block_user(db: Session, blocker_id: str, blocked_user_id: str) -> Tuple[bool, str]:
        """
        Block a user
        
        Args:
            db: Database session
            blocker_id: ID of user doing the blocking
            blocked_user_id: ID of user to block
            
        Returns:
            Tuple of (success: bool, message: str)
        """
        # Convert to UUIDs
        try:
            blocker_uuid = uuid.UUID(blocker_id)
            blocked_uuid = uuid.UUID(blocked_user_id)
        except (ValueError, AttributeError):
            return False, "Invalid user ID"
        
        # Can't block yourself
        if blocker_uuid == blocked_uuid:
            return False, "You cannot block yourself"
        
        # Check if blocked user exists
        blocked_user = db.query(User).filter(User.id == blocked_uuid).first()
        if not blocked_user:
            return False, "User not found"
        
        # Check if already blocked
        existing = db.query(Block).filter(
            Block.blocker_id == blocker_uuid,
            Block.blocked_id == blocked_uuid
        ).first()
        
        if existing:
            return False, "User is already blocked"
        
        # Create block
        block = Block(
            blocker_id=blocker_uuid,
            blocked_id=blocked_uuid
        )
        
        db.add(block)
        db.commit()
        db.refresh(block)
        
        return True, "User blocked successfully"
    
    @staticmethod
    def unblock_user(db: Session, blocker_id: str, blocked_user_id: str) -> Tuple[bool, str]:
        """
        Unblock a user
        
        Args:
            db: Database session
            blocker_id: ID of user doing the unblocking
            blocked_user_id: ID of user to unblock
            
        Returns:
            Tuple of (success: bool, message: str)
        """
        # Convert to UUIDs
        try:
            blocker_uuid = uuid.UUID(blocker_id)
            blocked_uuid = uuid.UUID(blocked_user_id)
        except (ValueError, AttributeError):
            return False, "Invalid user ID"
        
        # Find and delete block
        block = db.query(Block).filter(
            Block.blocker_id == blocker_uuid,
            Block.blocked_id == blocked_uuid
        ).first()
        
        if not block:
            return False, "User is not blocked"
        
        db.delete(block)
        db.commit()
        
        return True, "User unblocked successfully"
    
    @staticmethod
    def get_blocked_users(db: Session, blocker_id: str, skip: int = 0, limit: int = 100) -> Tuple[List[dict], int]:
        """
        Get list of users blocked by a user
        
        Args:
            db: Database session
            blocker_id: ID of user whose blocks to retrieve
            skip: Number of records to skip (pagination)
            limit: Maximum number of records to return
            
        Returns:
            Tuple of (list of blocked user data, total count)
        """
        try:
            blocker_uuid = uuid.UUID(blocker_id)
        except (ValueError, AttributeError):
            return [], 0
        
        # Query blocks with user and profile info
        query = db.query(Block, User, Profile).join(
            User, Block.blocked_id == User.id
        ).outerjoin(
            Profile, User.id == Profile.user_id
        ).filter(
            Block.blocker_id == blocker_uuid
        ).order_by(Block.created_at.desc())
        
        total = query.count()
        blocks = query.offset(skip).limit(limit).all()
        
        result = []
        for block, user, profile in blocks:
            result.append({
                "id": block.id,
                "blocked_user_id": user.id,
                "blocked_username": user.username,
                "blocked_display_name": profile.display_name if profile else None,
                "blocked_avatar_url": user.avatar_url,
                "created_at": block.created_at
            })
        
        return result, total
    
    @staticmethod
    def is_blocked(db: Session, blocker_id: str, blocked_id: str) -> bool:
        """
        Check if one user has blocked another
        
        Args:
            db: Database session
            blocker_id: ID of potential blocker
            blocked_id: ID of potentially blocked user
            
        Returns:
            True if blocked, False otherwise
        """
        try:
            blocker_uuid = uuid.UUID(blocker_id)
            blocked_uuid = uuid.UUID(blocked_id)
        except (ValueError, AttributeError):
            return False
        
        exists = db.query(Block).filter(
            Block.blocker_id == blocker_uuid,
            Block.blocked_id == blocked_uuid
        ).first()
        
        return exists is not None
    
    @staticmethod
    def is_blocking_or_blocked(db: Session, user1_id: str, user2_id: str) -> bool:
        """
        Check if either user has blocked the other
        
        Args:
            db: Database session
            user1_id: ID of first user
            user2_id: ID of second user
            
        Returns:
            True if either user has blocked the other, False otherwise
        """
        try:
            user1_uuid = uuid.UUID(user1_id)
            user2_uuid = uuid.UUID(user2_id)
        except (ValueError, AttributeError):
            return False
        
        exists = db.query(Block).filter(
            or_(
                and_(Block.blocker_id == user1_uuid, Block.blocked_id == user2_uuid),
                and_(Block.blocker_id == user2_uuid, Block.blocked_id == user1_uuid)
            )
        ).first()
        
        return exists is not None
