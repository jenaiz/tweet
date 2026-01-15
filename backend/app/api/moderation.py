"""
Moderation endpoints - Block, Mute, Report functionality
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session
from typing import Optional

from app.database import get_db
from app.models import User, ReportStatus
from app.schemas.moderation import (
    BlockResponse, BlockedUserListResponse,
    MuteResponse, MutedUserListResponse,
    ReportCreateRequest, ReportResponse, UserReportListResponse,
    ModerationReportListResponse, ModerationActionRequest, ModerationActionResponse
)
from app.dependencies import get_current_user
from app.services.block_service import BlockService
from app.services.mute_service import MuteService
from app.services.report_service import ReportService

router = APIRouter(prefix="/moderation", tags=["Moderation"])


# ========== BLOCK ENDPOINTS ==========

@router.post("/block/{user_id}", status_code=status.HTTP_201_CREATED)
async def block_user(
    user_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Block a user
    
    - **user_id**: UUID of the user to block
    """
    import logging
    logger = logging.getLogger(__name__)
    logger.info(f"Block request: blocker={current_user.username} ({current_user.id}), target_user_id={user_id}")
    
    success, message = BlockService.block_user(
        db=db,
        blocker_id=str(current_user.id),
        blocked_user_id=user_id
    )
    
    logger.info(f"Block result: success={success}, message={message}")
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return {"success": True, "message": message}


@router.delete("/block/{user_id}", status_code=status.HTTP_200_OK)
async def unblock_user(
    user_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Unblock a user
    
    - **user_id**: UUID of the user to unblock
    """
    import logging
    logger = logging.getLogger(__name__)
    logger.info(f"Unblock request: blocker={current_user.username} ({current_user.id}), target_user_id={user_id}")
    
    success, message = BlockService.unblock_user(
        db=db,
        blocker_id=str(current_user.id),
        blocked_user_id=user_id
    )
    
    logger.info(f"Unblock result: success={success}, message={message}")
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return {"success": True, "message": message}


@router.get("/blocks", response_model=BlockedUserListResponse)
async def get_blocked_users(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get list of users blocked by the current user
    
    - **page**: Page number (starts at 1)
    - **page_size**: Number of results per page (max 100)
    """
    skip = (page - 1) * page_size
    blocked_list, total = BlockService.get_blocked_users(
        db=db,
        blocker_id=str(current_user.id),
        skip=skip,
        limit=page_size
    )
    
    blocked_responses = [BlockResponse(**block) for block in blocked_list]
    
    return BlockedUserListResponse(
        blocked_users=blocked_responses,
        total=total
    )


# ========== MUTE ENDPOINTS ==========

@router.post("/mute/{user_id}", status_code=status.HTTP_201_CREATED)
async def mute_user(
    user_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Mute a user
    
    - **user_id**: UUID of the user to mute
    """
    import logging
    logger = logging.getLogger(__name__)
    logger.info(f"Mute request: muter={current_user.username} ({current_user.id}), target_user_id={user_id}")
    
    success, message = MuteService.mute_user(
        db=db,
        muter_id=str(current_user.id),
        muted_user_id=user_id
    )
    
    logger.info(f"Mute result: success={success}, message={message}")
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return {"success": True, "message": message}


@router.delete("/mute/{user_id}", status_code=status.HTTP_200_OK)
async def unmute_user(
    user_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Unmute a user
    
    - **user_id**: UUID of the user to unmute
    """
    import logging
    logger = logging.getLogger(__name__)
    logger.info(f"Unmute request: muter={current_user.username} ({current_user.id}), target_user_id={user_id}")
    
    success, message = MuteService.unmute_user(
        db=db,
        muter_id=str(current_user.id),
        muted_user_id=user_id
    )
    
    logger.info(f"Unmute result: success={success}, message={message}")
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return {"success": True, "message": message}


@router.get("/mutes", response_model=MutedUserListResponse)
async def get_muted_users(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get list of users muted by the current user
    
    - **page**: Page number (starts at 1)
    - **page_size**: Number of results per page (max 100)
    """
    skip = (page - 1) * page_size
    muted_list, total = MuteService.get_muted_users(
        db=db,
        muter_id=str(current_user.id),
        skip=skip,
        limit=page_size
    )
    
    muted_responses = [MuteResponse(**mute) for mute in muted_list]
    
    return MutedUserListResponse(
        muted_users=muted_responses,
        total=total
    )


# ========== REPORT ENDPOINTS ==========

@router.post("/reports", response_model=ReportResponse, status_code=status.HTTP_201_CREATED)
async def create_report(
    report_data: ReportCreateRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Create a report about a user or post
    
    - **reported_entity_type**: "user" or "post"
    - **reported_entity_id**: UUID of the entity being reported
    - **reason**: Reason for the report (spam, harassment, etc.)
    - **additional_info**: Optional additional details
    """
    import logging
    logger = logging.getLogger(__name__)
    logger.info(f"Report request: reporter={current_user.username} ({current_user.id}), entity_type={report_data.reported_entity_type}, entity_id={report_data.reported_entity_id}, reason={report_data.reason}")
    
    success, message, report = ReportService.create_report(
        db=db,
        reporter_id=str(current_user.id),
        reported_entity_type=report_data.reported_entity_type,
        reported_entity_id=str(report_data.reported_entity_id),
        reason=report_data.reason,
        additional_info=report_data.additional_info
    )
    
    logger.info(f"Report result: success={success}, message={message}, report_id={report.id if report else None}")
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    # Get reporter username
    return ReportResponse(
        id=report.id,
        reporter_id=report.reporter_id,
        reporter_username=current_user.username,
        reported_entity_type=report.reported_entity_type,
        reported_entity_id=report.reported_entity_id,
        reason=report.reason,
        additional_info=report.additional_info,
        status=report.status,
        reviewed_by_id=report.reviewed_by_id,
        reviewed_by_username=None,
        reviewed_at=report.reviewed_at,
        moderator_notes=report.moderator_notes,
        created_at=report.created_at,
        updated_at=report.updated_at
    )


@router.get("/reports", response_model=UserReportListResponse)
async def get_my_reports(
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get reports made by the current user
    
    - **page**: Page number (starts at 1)
    - **page_size**: Number of results per page (max 100)
    """
    skip = (page - 1) * page_size
    reports_list, total = ReportService.get_user_reports(
        db=db,
        user_id=str(current_user.id),
        skip=skip,
        limit=page_size
    )
    
    report_responses = [ReportResponse(**report) for report in reports_list]
    
    return UserReportListResponse(
        reports=report_responses,
        total=total
    )


# ========== ADMIN MODERATION ENDPOINTS ==========

@router.get("/admin/reports", response_model=ModerationReportListResponse)
async def get_all_reports(
    status_filter: Optional[ReportStatus] = Query(None, description="Filter by status"),
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get all reports (admin only)
    
    Requires admin or moderator privileges.
    
    - **status_filter**: Optional filter by report status
    - **page**: Page number (starts at 1)
    - **page_size**: Number of results per page (max 100)
    """
    # TODO: Add proper admin role check
    # For now, checking if user is verified (placeholder for admin check)
    if not current_user.is_verified:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin privileges required"
        )
    
    skip = (page - 1) * page_size
    reports_list, status_counts = ReportService.get_all_reports(
        db=db,
        status=status_filter,
        skip=skip,
        limit=page_size
    )
    
    report_responses = [ReportResponse(**report) for report in reports_list]
    
    return ModerationReportListResponse(
        reports=report_responses,
        total=status_counts["total"],
        pending_count=status_counts["pending_count"],
        reviewed_count=status_counts["reviewed_count"],
        resolved_count=status_counts["resolved_count"],
        dismissed_count=status_counts["dismissed_count"]
    )


@router.put("/admin/reports/{report_id}", response_model=ModerationActionResponse)
async def moderate_report(
    report_id: str,
    action_data: ModerationActionRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Take moderator action on a report (admin only)
    
    Requires admin or moderator privileges.
    
    - **report_id**: UUID of the report
    - **status**: New status for the report
    - **moderator_notes**: Optional notes from moderator
    """
    # TODO: Add proper admin role check
    if not current_user.is_verified:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin privileges required"
        )
    
    success, message, action_result = ReportService.moderate_report(
        db=db,
        report_id=report_id,
        moderator_id=str(current_user.id),
        new_status=action_data.status,
        moderator_notes=action_data.moderator_notes
    )
    
    if not success:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=message
        )
    
    return ModerationActionResponse(**action_result)
