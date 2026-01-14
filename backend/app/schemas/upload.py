"""
Upload response schemas
"""
from pydantic import BaseModel


class UploadResponse(BaseModel):
    """Response for file uploads"""
    url: str
    message: str
