"""
Report service layer - Content reporting and moderation
"""
import uuid
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, func
from typing import List, Tuple, Optional
from datetime import datetime

from app.models import Report, ReportEntityType, ReportStatus, ReportReason, User, Profile, Post


class ReportService:
    """Service for report and moderation operations"""
    
    @staticmethod
    def create_report(
        db: Session,
        reporter_id: str,
        reported_entity_type: ReportEntityType,
        reported_entity_id: str,
        reason: ReportReason,
        additional_info: Optional[str] = None
    ) -> Tuple[bool, str, Optional[Report]]:
        """
        Create a new report
        
        Args:
            db: Database session
            reporter_id: ID of user making the report
            reported_entity_type: Type of entity (user or post)
            reported_entity_id: ID of entity being reported
            reason: Reason for report
            additional_info: Optional additional details
            
        Returns:
            Tuple of (success: bool, message: str, report: Optional[Report])
        """
        # Convert to UUIDs
        try:
            reporter_uuid = uuid.UUID(reporter_id)
            reported_uuid = uuid.UUID(reported_entity_id)
        except (ValueError, AttributeError):
            return False, "Invalid ID format", None
        
        # Validate reported entity exists
        if reported_entity_type == ReportEntityType.USER:
            entity = db.query(User).filter(User.id == reported_uuid).first()
            if not entity:
                return False, "Reported user not found", None
            # Can't report yourself
            if reporter_uuid == reported_uuid:
                return False, "You cannot report yourself", None
        elif reported_entity_type == ReportEntityType.POST:
            entity = db.query(Post).filter(Post.id == reported_uuid).first()
            if not entity:
                return False, "Reported post not found", None
            # Can't report your own post
            if entity.user_id == reporter_uuid:
                return False, "You cannot report your own post", None
        
        # Check for duplicate recent report (within last 24 hours)
        from datetime import timedelta
        recent_threshold = datetime.utcnow() - timedelta(hours=24)
        existing = db.query(Report).filter(
            Report.reporter_id == reporter_uuid,
            Report.reported_entity_type == reported_entity_type,
            Report.reported_entity_id == reported_uuid,
            Report.created_at >= recent_threshold
        ).first()
        
        if existing:
            return False, "You have already reported this recently", None
        
        # Create report
        report = Report(
            reporter_id=reporter_uuid,
            reported_entity_type=reported_entity_type,
            reported_entity_id=reported_uuid,
            reason=reason,
            additional_info=additional_info,
            status=ReportStatus.PENDING
        )
        
        db.add(report)
        db.commit()
        db.refresh(report)
        
        return True, "Report submitted successfully", report
    
    @staticmethod
    def get_user_reports(db: Session, user_id: str, skip: int = 0, limit: int = 50) -> Tuple[List[dict], int]:
        """
        Get reports made by a specific user
        
        Args:
            db: Database session
            user_id: ID of user whose reports to retrieve
            skip: Number of records to skip
            limit: Maximum number of records to return
            
        Returns:
            Tuple of (list of report data, total count)
        """
        try:
            user_uuid = uuid.UUID(user_id)
        except (ValueError, AttributeError):
            return [], 0
        
        query = db.query(Report, User).outerjoin(
            User, Report.reviewed_by_id == User.id
        ).filter(
            Report.reporter_id == user_uuid
        ).order_by(Report.created_at.desc())
        
        total = query.count()
        reports = query.offset(skip).limit(limit).all()
        
        result = []
        reporter = db.query(User).filter(User.id == user_uuid).first()
        reporter_username = reporter.username if reporter else "unknown"
        
        for report, reviewer in reports:
            result.append({
                "id": report.id,
                "reporter_id": report.reporter_id,
                "reporter_username": reporter_username,
                "reported_entity_type": report.reported_entity_type,
                "reported_entity_id": report.reported_entity_id,
                "reason": report.reason,
                "additional_info": report.additional_info,
                "status": report.status,
                "reviewed_by_id": report.reviewed_by_id,
                "reviewed_by_username": reviewer.username if reviewer else None,
                "reviewed_at": report.reviewed_at,
                "moderator_notes": report.moderator_notes,
                "created_at": report.created_at,
                "updated_at": report.updated_at
            })
        
        return result, total
    
    @staticmethod
    def get_all_reports(
        db: Session,
        status: Optional[ReportStatus] = None,
        skip: int = 0,
        limit: int = 50
    ) -> Tuple[List[dict], dict]:
        """
        Get all reports (admin view) with optional status filter
        
        Args:
            db: Database session
            status: Optional status filter
            skip: Number of records to skip
            limit: Maximum number of records to return
            
        Returns:
            Tuple of (list of report data, status counts dict)
        """
        # Build base query
        query = db.query(Report, User.username.label("reporter_username"), User.username.label("reviewer_username")).outerjoin(
            User, Report.reviewed_by_id == User.id
        )
        
        # Apply status filter if provided
        if status:
            query = query.filter(Report.status == status)
        
        query = query.order_by(Report.created_at.desc())
        
        total = query.count()
        reports_data = query.offset(skip).limit(limit).all()
        
        # Get reporter usernames
        reporter_ids = [r.reporter_id for r, _, _ in reports_data]
        reporters = db.query(User.id, User.username).filter(User.id.in_(reporter_ids)).all()
        reporter_map = {str(r.id): r.username for r in reporters}
        
        # Build result
        result = []
        for report, _, reviewer_username in reports_data:
            result.append({
                "id": report.id,
                "reporter_id": report.reporter_id,
                "reporter_username": reporter_map.get(str(report.reporter_id), "unknown"),
                "reported_entity_type": report.reported_entity_type,
                "reported_entity_id": report.reported_entity_id,
                "reason": report.reason,
                "additional_info": report.additional_info,
                "status": report.status,
                "reviewed_by_id": report.reviewed_by_id,
                "reviewed_by_username": reviewer_username,
                "reviewed_at": report.reviewed_at,
                "moderator_notes": report.moderator_notes,
                "created_at": report.created_at,
                "updated_at": report.updated_at
            })
        
        # Get status counts
        status_counts = {
            "total": db.query(Report).count(),
            "pending_count": db.query(Report).filter(Report.status == ReportStatus.PENDING).count(),
            "reviewed_count": db.query(Report).filter(Report.status == ReportStatus.REVIEWED).count(),
            "resolved_count": db.query(Report).filter(Report.status == ReportStatus.RESOLVED).count(),
            "dismissed_count": db.query(Report).filter(Report.status == ReportStatus.DISMISSED).count(),
        }
        
        return result, status_counts
    
    @staticmethod
    def moderate_report(
        db: Session,
        report_id: str,
        moderator_id: str,
        new_status: ReportStatus,
        moderator_notes: Optional[str] = None
    ) -> Tuple[bool, str, Optional[dict]]:
        """
        Take moderator action on a report
        
        Args:
            db: Database session
            report_id: ID of report to moderate
            moderator_id: ID of moderator taking action
            new_status: New status for the report
            moderator_notes: Optional notes from moderator
            
        Returns:
            Tuple of (success: bool, message: str, action_data: Optional[dict])
        """
        # Convert to UUIDs
        try:
            report_uuid = uuid.UUID(report_id)
            moderator_uuid = uuid.UUID(moderator_id)
        except (ValueError, AttributeError):
            return False, "Invalid ID format", None
        
        # Find report
        report = db.query(Report).filter(Report.id == report_uuid).first()
        if not report:
            return False, "Report not found", None
        
        # Update report
        report.status = new_status
        report.reviewed_by_id = moderator_uuid
        report.reviewed_at = datetime.utcnow()
        report.moderator_notes = moderator_notes
        report.updated_at = datetime.utcnow()
        
        db.commit()
        db.refresh(report)
        
        # Get moderator username
        moderator = db.query(User).filter(User.id == moderator_uuid).first()
        moderator_username = moderator.username if moderator else "unknown"
        
        action_data = {
            "report_id": report.id,
            "status": report.status,
            "reviewed_by_id": report.reviewed_by_id,
            "reviewed_by_username": moderator_username,
            "reviewed_at": report.reviewed_at,
            "moderator_notes": report.moderator_notes,
            "message": f"Report status updated to {new_status.value}"
        }
        
        return True, "Moderation action completed", action_data
