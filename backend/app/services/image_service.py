"""
Image service for handling image uploads, compression, and storage
"""
import os
import uuid
from pathlib import Path
from typing import Optional, Tuple
from PIL import Image
from fastapi import UploadFile, HTTPException
import aiofiles

# Base upload directory
UPLOAD_DIR = Path(__file__).parent.parent / "uploads"

# Image configurations
IMAGE_CONFIGS = {
    "avatar": {
        "max_size": (400, 400),
        "quality": 85,
        "format": "JPEG",
        "directory": UPLOAD_DIR / "avatars"
    },
    "banner": {
        "max_size": (1500, 500),
        "quality": 85,
        "format": "JPEG",
        "directory": UPLOAD_DIR / "banners"
    },
    "post": {
        "max_size": (1200, 1200),
        "quality": 90,
        "format": "JPEG",
        "directory": UPLOAD_DIR / "posts"
    }
}

# Allowed extensions
ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png", "gif", "webp"}
MAX_FILE_SIZE = 10 * 1024 * 1024  # 10MB


class ImageService:
    """Service for handling image operations"""

    @staticmethod
    def _validate_image(file: UploadFile) -> None:
        """Validate image file"""
        # Check extension
        if not file.filename:
            raise HTTPException(status_code=400, detail="No filename provided")
        
        extension = file.filename.split(".")[-1].lower()
        if extension not in ALLOWED_EXTENSIONS:
            raise HTTPException(
                status_code=400,
                detail=f"Invalid file type. Allowed: {', '.join(ALLOWED_EXTENSIONS)}"
            )
        
        # Check content type
        if not file.content_type or not file.content_type.startswith("image/"):
            raise HTTPException(status_code=400, detail="File must be an image")

    @staticmethod
    async def _save_temp_file(file: UploadFile) -> Path:
        """Save uploaded file to temporary location"""
        # Create temp directory if it doesn't exist
        temp_dir = UPLOAD_DIR / "temp"
        temp_dir.mkdir(parents=True, exist_ok=True)
        
        # Generate unique filename
        temp_filename = f"{uuid.uuid4()}.tmp"
        temp_path = temp_dir / temp_filename
        
        # Save file
        async with aiofiles.open(temp_path, "wb") as f:
            content = await file.read()
            
            # Check file size
            if len(content) > MAX_FILE_SIZE:
                raise HTTPException(
                    status_code=400,
                    detail=f"File too large. Maximum size is {MAX_FILE_SIZE // (1024*1024)}MB"
                )
            
            await f.write(content)
        
        return temp_path

    @staticmethod
    def _process_image(
        input_path: Path,
        output_path: Path,
        max_size: Tuple[int, int],
        quality: int,
        format: str
    ) -> None:
        """Process image: resize, compress, and save"""
        try:
            with Image.open(input_path) as img:
                # Convert RGBA to RGB if saving as JPEG
                if format == "JPEG" and img.mode in ("RGBA", "P"):
                    rgb_img = Image.new("RGB", img.size, (255, 255, 255))
                    if img.mode == "P":
                        img = img.convert("RGBA")
                    rgb_img.paste(img, mask=img.split()[-1] if img.mode == "RGBA" else None)
                    img = rgb_img
                
                # Resize if needed (maintain aspect ratio)
                img.thumbnail(max_size, Image.Resampling.LANCZOS)
                
                # Save processed image
                img.save(output_path, format=format, quality=quality, optimize=True)
        except Exception as e:
            raise HTTPException(status_code=400, detail=f"Error processing image: {str(e)}")

    @staticmethod
    async def upload_image(
        file: UploadFile,
        image_type: str,
        base_url: str = "http://localhost:8000"
    ) -> str:
        """
        Upload and process an image
        
        Args:
            file: The uploaded file
            image_type: Type of image (avatar, banner, post)
            base_url: Base URL for constructing absolute URLs
            
        Returns:
            Absolute URL path to the uploaded image
        """
        # Validate
        ImageService._validate_image(file)
        
        if image_type not in IMAGE_CONFIGS:
            raise HTTPException(status_code=400, detail=f"Invalid image type: {image_type}")
        
        config = IMAGE_CONFIGS[image_type]
        
        # Save to temp location
        temp_path = await ImageService._save_temp_file(file)
        
        try:
            # Generate unique filename
            unique_filename = f"{uuid.uuid4()}.jpg"
            
            # Ensure output directory exists
            config["directory"].mkdir(parents=True, exist_ok=True)
            
            # Process and save image
            output_path = config["directory"] / unique_filename
            ImageService._process_image(
                input_path=temp_path,
                output_path=output_path,
                max_size=config["max_size"],
                quality=config["quality"],
                format=config["format"]
            )
            
            # Return absolute URL
            relative_url = f"/uploads/{image_type}s/{unique_filename}"
            return f"{base_url}{relative_url}"
            
        finally:
            # Clean up temp file
            if temp_path.exists():
                temp_path.unlink()

    @staticmethod
    def delete_image(image_url: Optional[str]) -> None:
        """Delete an image from storage"""
        if not image_url:
            return
        
        # Extract path from URL
        # Format: /uploads/avatars/filename.jpg
        try:
            parts = image_url.strip("/").split("/")
            if len(parts) >= 3 and parts[0] == "uploads":
                image_path = UPLOAD_DIR / parts[1] / parts[2]
                if image_path.exists():
                    image_path.unlink()
        except Exception:
            # Silently fail if image doesn't exist
            pass

    @staticmethod
    def get_image_path(image_url: Optional[str]) -> Optional[Path]:
        """Get absolute path for an image URL"""
        if not image_url:
            return None
        
        try:
            parts = image_url.strip("/").split("/")
            if len(parts) >= 3 and parts[0] == "uploads":
                return UPLOAD_DIR / parts[1] / parts[2]
        except Exception:
            return None
        
        return None
