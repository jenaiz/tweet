"""
Upload endpoints for handling file uploads
"""
from fastapi import APIRouter, Depends, UploadFile, File, HTTPException
from sqlalchemy.orm import Session
from app.database import get_db
from app.services.image_service import ImageService
from app.dependencies.auth import get_current_user
from app.models.user import User
from app.schemas.upload import UploadResponse

router = APIRouter(prefix="/upload", tags=["upload"])


@router.post("/avatar", response_model=UploadResponse)
async def upload_avatar(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Upload user avatar"""
    # Delete old avatar if exists
    if current_user.avatar_url:
        ImageService.delete_image(current_user.avatar_url)
    
    # Upload new avatar
    avatar_url = await ImageService.upload_image(file, "avatar")
    
    # Update user record
    current_user.avatar_url = avatar_url
    db.commit()
    
    return UploadResponse(url=avatar_url, message="Avatar uploaded successfully")


@router.post("/banner", response_model=UploadResponse)
async def upload_banner(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Upload profile banner"""
    # Delete old banner if exists
    if current_user.profile and current_user.profile.banner_url:
        ImageService.delete_image(current_user.profile.banner_url)
    
    # Upload new banner
    banner_url = await ImageService.upload_image(file, "banner")
    
    # Update profile record
    if not current_user.profile:
        raise HTTPException(status_code=400, detail="Profile not found")
    
    current_user.profile.banner_url = banner_url
    db.commit()
    
    return UploadResponse(url=banner_url, message="Banner uploaded successfully")


@router.post("/media", response_model=UploadResponse)
async def upload_media(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user)
):
    """Upload post media (for creating posts with images)"""
    # Upload image
    media_url = await ImageService.upload_image(file, "post")
    
    return UploadResponse(url=media_url, message="Media uploaded successfully")
