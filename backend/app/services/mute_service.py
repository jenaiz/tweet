"""
Mute service layer - User muting functionality
"""
import uuid
from sqlalchemy.orm import Session
from sqlalchemy import and_
from typing import List, Tuple

from app.models import Mute, User, Profile


class MuteService:
    """Service for mute operations"""
    
    @staticmethod
    def mute_user(db: Session, muter_id: str, muted_user_id: str) -> Tuple[bool, str]:
        """
        Mute a user
        
        Args:
            db: Database session
            muter_id: ID of user doing the muting
            muted_user_id: ID of user to mute
            
        Returns:
            Tuple of (success: bool, message: str)
        """
        # Convert to UUIDs
        try:
            muter_uuid = uuid.UUID(muter_id)
            muted_uuid = uuid.UUID(muted_user_id)
        except (ValueError, AttributeError):
            return False, "Invalid user ID"
        
        # Can't mute yourself
        if muter_uuid == muted_uuid:
            return False, "You cannot mute yourself"
        
        # Check if muted user exists
        muted_user = db.query(User).filter(User.id == muted_uuid).first()
        if not muted_user:
            return False, "User not found"
        
        # Check if already muted
        existing = db.query(Mute).filter(
            Mute.muter_id == muter_uuid,
            Mute.muted_id == muted_uuid
        ).first()
        
        if existing:
            return False, "User is already muted"
        
        # Create mute
        mute = Mute(
            muter_id=muter_uuid,
            muted_id=muted_uuid
        )
        
        db.add(mute)
        db.commit()
        db.refresh(mute)
        
        return True, "User muted successfully"
    
    @staticmethod
    def unmute_user(db: Session, muter_id: str, muted_user_id: str) -> Tuple[bool, str]:
        """
        Unmute a user
        
        Args:
            db: Database session
            muter_id: ID of user doing the unmuting
            muted_user_id: ID of user to unmute
            
        Returns:
            Tuple of (success: bool, message: str)
        """
        # Convert to UUIDs
        try:
            muter_uuid = uuid.UUID(muter_id)
            muted_uuid = uuid.UUID(muted_user_id)
        except (ValueError, AttributeError):
            return False, "Invalid user ID"
        
        # Find and delete mute
        mute = db.query(Mute).filter(
            Mute.muter_id == muter_uuid,
            Mute.muted_id == muted_uuid
        ).first()
        
        if not mute:
            return False, "User is not muted"
        
        db.delete(mute)
        db.commit()
        
        return True, "User unmuted successfully"
    
    @staticmethod
    def get_muted_users(db: Session, muter_id: str, skip: int = 0, limit: int = 100) -> Tuple[List[dict], int]:
        """
        Get list of users muted by a user
        
        Args:
            db: Database session
            muter_id: ID of user whose mutes to retrieve
            skip: Number of records to skip (pagination)
            limit: Maximum number of records to return
            
        Returns:
            Tuple of (list of muted user data, total count)
        """
        try:
            muter_uuid = uuid.UUID(muter_id)
        except (ValueError, AttributeError):
            return [], 0
        
        # Query mutes with user and profile info
        query = db.query(Mute, User, Profile).join(
            User, Mute.muted_id == User.id
        ).outerjoin(
            Profile, User.id == Profile.user_id
        ).filter(
            Mute.muter_id == muter_uuid
        ).order_by(Mute.created_at.desc())
        
        total = query.count()
        mutes = query.offset(skip).limit(limit).all()
        
        result = []
        for mute, user, profile in mutes:
            result.append({
                "id": mute.id,
                "muted_user_id": user.id,
                "muted_username": user.username,
                "muted_display_name": profile.display_name if profile else None,
                "muted_avatar_url": user.avatar_url,
                "created_at": mute.created_at
            })
        
        return result, total
    
    @staticmethod
    def is_muted(db: Session, muter_id: str, muted_id: str) -> bool:
        """
        Check if one user has muted another
        
        Args:
            db: Database session
            muter_id: ID of potential muter
            muted_id: ID of potentially muted user
            
        Returns:
            True if muted, False otherwise
        """
        try:
            muter_uuid = uuid.UUID(muter_id)
            muted_uuid = uuid.UUID(muted_id)
        except (ValueError, AttributeError):
            return False
        
        exists = db.query(Mute).filter(
            Mute.muter_id == muter_uuid,
            Mute.muted_id == muted_uuid
        ).first()
        
        return exists is not None
    
    @staticmethod
    def get_muted_user_ids(db: Session, muter_id: str) -> List[uuid.UUID]:
        """
        Get list of muted user IDs for timeline filtering
        
        Args:
            db: Database session
            muter_id: ID of user whose muted list to retrieve
            
        Returns:
            List of UUIDs of muted users
        """
        try:
            muter_uuid = uuid.UUID(muter_id)
        except (ValueError, AttributeError):
            return []
        
        mutes = db.query(Mute.muted_id).filter(
            Mute.muter_id == muter_uuid
        ).all()
        
        return [mute[0] for mute in mutes]
