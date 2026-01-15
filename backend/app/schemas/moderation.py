"""
Moderation schemas for request/response serialization
"""
from datetime import datetime
from typing import Optional
from pydantic import BaseModel, Field
from uuid import UUID

from app.models.report import ReportEntityType, ReportStatus, ReportReason


# Block schemas
class BlockResponse(BaseModel):
    """Response schema for block relationship"""
    id: UUID
    blocked_user_id: UUID
    blocked_username: str
    blocked_display_name: Optional[str] = None
    blocked_avatar_url: Optional[str] = None
    created_at: datetime
    
    class Config:
        from_attributes = True


class BlockedUserListResponse(BaseModel):
    """Response schema for list of blocked users"""
    blocked_users: list[BlockResponse]
    total: int


# Mute schemas
class MuteResponse(BaseModel):
    """Response schema for mute relationship"""
    id: UUID
    muted_user_id: UUID
    muted_username: str
    muted_display_name: Optional[str] = None
    muted_avatar_url: Optional[str] = None
    created_at: datetime
    
    class Config:
        from_attributes = True


class MutedUserListResponse(BaseModel):
    """Response schema for list of muted users"""
    muted_users: list[MuteResponse]
    total: int


# Report schemas
class ReportCreateRequest(BaseModel):
    """Request schema for creating a report"""
    reported_entity_type: ReportEntityType
    reported_entity_id: UUID
    reason: ReportReason
    additional_info: Optional[str] = Field(None, max_length=1000)


class ReportResponse(BaseModel):
    """Response schema for a report"""
    id: UUID
    reporter_id: UUID
    reporter_username: str
    reported_entity_type: ReportEntityType
    reported_entity_id: UUID
    reason: ReportReason
    additional_info: Optional[str] = None
    status: ReportStatus
    reviewed_by_id: Optional[UUID] = None
    reviewed_by_username: Optional[str] = None
    reviewed_at: Optional[datetime] = None
    moderator_notes: Optional[str] = None
    created_at: datetime
    updated_at: datetime
    
    class Config:
        from_attributes = True


class UserReportListResponse(BaseModel):
    """Response schema for list of user's reports"""
    reports: list[ReportResponse]
    total: int


class ModerationReportListResponse(BaseModel):
    """Response schema for admin moderation report list"""
    reports: list[ReportResponse]
    total: int
    pending_count: int
    reviewed_count: int
    resolved_count: int
    dismissed_count: int


class ModerationActionRequest(BaseModel):
    """Request schema for moderator action on a report"""
    status: ReportStatus = Field(..., description="New status for the report")
    moderator_notes: Optional[str] = Field(None, max_length=2000, description="Notes from moderator")


class ModerationActionResponse(BaseModel):
    """Response schema after moderator takes action"""
    report_id: UUID
    status: ReportStatus
    reviewed_by_id: UUID
    reviewed_by_username: str
    reviewed_at: datetime
    moderator_notes: Optional[str] = None
    message: str
    
    class Config:
        from_attributes = True
