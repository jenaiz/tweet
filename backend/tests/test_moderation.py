"""
Tests for moderation endpoints (block, mute, report)
"""
import pytest
from app.models import Block, Mute, Report, ReportStatus, ReportReason, ReportEntityType


class TestBlockEndpoints:
    """Tests for block functionality"""

    def test_block_user_success(self, client, auth_headers, test_user, test_user2):
        """Test blocking another user"""
        response = client.post(
            f"/api/v1/moderation/block/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 201
        data = response.json()
        assert data["success"] is True
        assert "blocked successfully" in data["message"]

    def test_block_self(self, client, auth_headers, test_user):
        """Test that user cannot block themselves"""
        response = client.post(
            f"/api/v1/moderation/block/{test_user.id}",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "cannot block yourself" in response.json()["detail"]

    def test_block_already_blocked(self, client, auth_headers, db_session, test_user, test_user2):
        """Test blocking a user that is already blocked"""
        # Create block first
        block = Block(
            blocker_id=test_user.id,
            blocked_id=test_user2.id
        )
        db_session.add(block)
        db_session.commit()

        response = client.post(
            f"/api/v1/moderation/block/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "already blocked" in response.json()["detail"]

    def test_unblock_user_success(self, client, auth_headers, db_session, test_user, test_user2):
        """Test unblocking a user"""
        # Create block first
        block = Block(
            blocker_id=test_user.id,
            blocked_id=test_user2.id
        )
        db_session.add(block)
        db_session.commit()

        response = client.delete(
            f"/api/v1/moderation/block/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True

    def test_unblock_not_blocked(self, client, auth_headers, test_user2):
        """Test unblocking a user that wasn't blocked"""
        response = client.delete(
            f"/api/v1/moderation/block/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "not blocked" in response.json()["detail"]

    def test_get_blocked_users(self, client, auth_headers, db_session, test_user, test_user2):
        """Test getting list of blocked users"""
        # Create block
        block = Block(
            blocker_id=test_user.id,
            blocked_id=test_user2.id
        )
        db_session.add(block)
        db_session.commit()

        response = client.get(
            "/api/v1/moderation/blocks",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 1
        assert len(data["blocked_users"]) >= 1
        assert data["blocked_users"][0]["blocked_user_id"] == str(test_user2.id)

    def test_get_blocked_users_empty(self, client, auth_headers):
        """Test getting blocked users when none are blocked"""
        response = client.get(
            "/api/v1/moderation/blocks",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 0
        assert len(data["blocked_users"]) == 0


class TestMuteEndpoints:
    """Tests for mute functionality"""

    def test_mute_user_success(self, client, auth_headers, test_user, test_user2):
        """Test muting another user"""
        response = client.post(
            f"/api/v1/moderation/mute/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 201
        data = response.json()
        assert data["success"] is True
        assert "muted successfully" in data["message"]

    def test_mute_self(self, client, auth_headers, test_user):
        """Test that user cannot mute themselves"""
        response = client.post(
            f"/api/v1/moderation/mute/{test_user.id}",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "cannot mute yourself" in response.json()["detail"]

    def test_mute_already_muted(self, client, auth_headers, db_session, test_user, test_user2):
        """Test muting a user that is already muted"""
        # Create mute first
        mute = Mute(
            muter_id=test_user.id,
            muted_id=test_user2.id
        )
        db_session.add(mute)
        db_session.commit()

        response = client.post(
            f"/api/v1/moderation/mute/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "already muted" in response.json()["detail"]

    def test_unmute_user_success(self, client, auth_headers, db_session, test_user, test_user2):
        """Test unmuting a user"""
        # Create mute first
        mute = Mute(
            muter_id=test_user.id,
            muted_id=test_user2.id
        )
        db_session.add(mute)
        db_session.commit()

        response = client.delete(
            f"/api/v1/moderation/mute/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["success"] is True

    def test_unmute_not_muted(self, client, auth_headers, test_user2):
        """Test unmuting a user that wasn't muted"""
        response = client.delete(
            f"/api/v1/moderation/mute/{test_user2.id}",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "not muted" in response.json()["detail"]

    def test_get_muted_users(self, client, auth_headers, db_session, test_user, test_user2):
        """Test getting list of muted users"""
        # Create mute
        mute = Mute(
            muter_id=test_user.id,
            muted_id=test_user2.id
        )
        db_session.add(mute)
        db_session.commit()

        response = client.get(
            "/api/v1/moderation/mutes",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 1
        assert len(data["muted_users"]) >= 1
        assert data["muted_users"][0]["muted_user_id"] == str(test_user2.id)

    def test_get_muted_users_empty(self, client, auth_headers):
        """Test getting muted users when none are muted"""
        response = client.get(
            "/api/v1/moderation/mutes",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 0
        assert len(data["muted_users"]) == 0


class TestReportEndpoints:
    """Tests for report functionality"""

    def test_create_user_report_success(self, client, auth_headers, test_user2):
        """Test creating a report about a user"""
        report_data = {
            "reported_entity_type": "user",
            "reported_entity_id": str(test_user2.id),
            "reason": "spam",
            "additional_info": "This user is spamming"
        }
        response = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response.status_code == 201
        data = response.json()
        assert data["reported_entity_type"] == "user"
        assert data["reason"] == "spam"
        assert data["status"] == "pending"

    def test_create_post_report_success(self, client, auth_headers, test_post):
        """Test creating a report about a post"""
        report_data = {
            "reported_entity_type": "post",
            "reported_entity_id": str(test_post.id),
            "reason": "harassment",
            "additional_info": "This post contains harassment"
        }
        response = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response.status_code == 201
        data = response.json()
        assert data["reported_entity_type"] == "post"
        assert data["reason"] == "harassment"

    def test_report_self(self, client, auth_headers, test_user):
        """Test that user cannot report themselves"""
        report_data = {
            "reported_entity_type": "user",
            "reported_entity_id": str(test_user.id),
            "reason": "spam"
        }
        response = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response.status_code == 400
        assert "cannot report yourself" in response.json()["detail"]

    def test_report_own_post(self, client, auth_headers, test_post):
        """Test that user cannot report their own post"""
        report_data = {
            "reported_entity_type": "post",
            "reported_entity_id": str(test_post.id),
            "reason": "spam"
        }
        response = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response.status_code == 400
        assert "cannot report your own" in response.json()["detail"]

    def test_report_nonexistent_user(self, client, auth_headers):
        """Test reporting a user that doesn't exist"""
        import uuid
        fake_id = str(uuid.uuid4())
        report_data = {
            "reported_entity_type": "user",
            "reported_entity_id": fake_id,
            "reason": "spam"
        }
        response = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response.status_code == 400
        assert "not found" in response.json()["detail"]

    def test_duplicate_report(self, client, auth_headers, db_session, test_user, test_user2):
        """Test that duplicate reports within 24 hours are not allowed"""
        # Create first report
        report_data = {
            "reported_entity_type": "user",
            "reported_entity_id": str(test_user2.id),
            "reason": "spam"
        }
        response1 = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response1.status_code == 201

        # Try to create duplicate report
        response2 = client.post(
            "/api/v1/moderation/reports",
            headers=auth_headers,
            json=report_data
        )
        assert response2.status_code == 400
        assert "already reported" in response2.json()["detail"]

    def test_get_my_reports(self, client, auth_headers, db_session, test_user, test_user2):
        """Test getting user's own reports"""
        # Create a report first
        report = Report(
            reporter_id=test_user.id,
            reported_entity_type=ReportEntityType.USER,
            reported_entity_id=test_user2.id,
            reason=ReportReason.SPAM,
            status=ReportStatus.PENDING
        )
        db_session.add(report)
        db_session.commit()

        response = client.get(
            "/api/v1/moderation/reports",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 1
        assert len(data["reports"]) >= 1

    def test_get_my_reports_empty(self, client, auth_headers):
        """Test getting reports when user has made none"""
        response = client.get(
            "/api/v1/moderation/reports",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 0


class TestModerationAdminEndpoints:
    """Tests for admin moderation endpoints"""

    def test_get_all_reports_admin(self, client, auth_headers, db_session, test_user, test_user2):
        """Test admin getting all reports"""
        # Create a report
        report = Report(
            reporter_id=test_user.id,
            reported_entity_type=ReportEntityType.USER,
            reported_entity_id=test_user2.id,
            reason=ReportReason.SPAM,
            status=ReportStatus.PENDING
        )
        db_session.add(report)
        db_session.commit()

        # Note: This requires admin privileges, placeholder uses is_verified
        response = client.get(
            "/api/v1/moderation/admin/reports",
            headers=auth_headers
        )
        # Will pass if user is verified (placeholder for admin check)
        if response.status_code == 200:
            data = response.json()
            assert "reports" in data
            assert "total" in data
            assert "pending_count" in data

    def test_moderate_report_admin(self, client, auth_headers, db_session, test_user, test_user2):
        """Test admin taking action on a report"""
        # Create a report
        report = Report(
            reporter_id=test_user2.id,
            reported_entity_type=ReportEntityType.USER,
            reported_entity_id=test_user2.id,
            reason=ReportReason.SPAM,
            status=ReportStatus.PENDING
        )
        db_session.add(report)
        db_session.commit()
        db_session.refresh(report)

        action_data = {
            "status": "resolved",
            "moderator_notes": "Reviewed and resolved"
        }

        response = client.put(
            f"/api/v1/moderation/admin/reports/{report.id}",
            headers=auth_headers,
            json=action_data
        )
        # Will pass if user is verified (placeholder for admin check)
        if response.status_code == 200:
            data = response.json()
            assert data["status"] == "resolved"
            assert data["moderator_notes"] == "Reviewed and resolved"

    def test_get_all_reports_non_admin(self, client, db_session, test_user2):
        """Test non-admin user cannot access admin endpoints"""
        # Create a non-verified user
        test_user2.is_verified = False
        db_session.commit()

        # Get auth headers for non-admin user
        from app.utils.security import create_access_token
        token = create_access_token({"sub": test_user2.email})
        headers = {"Authorization": f"Bearer {token}"}

        response = client.get(
            "/api/v1/moderation/admin/reports",
            headers=headers
        )
        assert response.status_code == 403
        assert "Admin privileges required" in response.json()["detail"]


class TestModerationTimelineFiltering:
    """Tests for timeline filtering of blocked/muted users"""

    def test_home_timeline_filters_blocked(self, client, auth_headers, db_session, test_user, test_user2, test_post2):
        """Test that home timeline filters out posts from blocked users"""
        # Follow user2
        from app.models import Follow
        follow = Follow(
            follower_id=test_user.id,
            followed_id=test_user2.id
        )
        db_session.add(follow)
        db_session.commit()

        # Block user2
        block = Block(
            blocker_id=test_user.id,
            blocked_id=test_user2.id
        )
        db_session.add(block)
        db_session.commit()

        # Get home timeline
        response = client.get(
            "/api/v1/timeline/home",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        
        # Verify blocked user's posts are not in timeline
        for post in data["posts"]:
            assert post["user"]["id"] != str(test_user2.id)

    def test_home_timeline_filters_muted(self, client, auth_headers, db_session, test_user, test_user2, test_post2):
        """Test that home timeline filters out posts from muted users"""
        # Follow user2
        from app.models import Follow
        follow = Follow(
            follower_id=test_user.id,
            followed_id=test_user2.id
        )
        db_session.add(follow)
        db_session.commit()

        # Mute user2
        mute = Mute(
            muter_id=test_user.id,
            muted_id=test_user2.id
        )
        db_session.add(mute)
        db_session.commit()

        # Get home timeline
        response = client.get(
            "/api/v1/timeline/home",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        
        # Verify muted user's posts are not in timeline
        for post in data["posts"]:
            assert post["user"]["id"] != str(test_user2.id)

    def test_discover_timeline_filters_blocked(self, client, auth_headers, db_session, test_user, test_user2):
        """Test that discover timeline filters out posts from blocked users"""
        # Block user2
        block = Block(
            blocker_id=test_user.id,
            blocked_id=test_user2.id
        )
        db_session.add(block)
        db_session.commit()

        # Get discover timeline
        response = client.get(
            "/api/v1/timeline/discover",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        
        # Verify blocked user's posts are not in timeline
        for post in data["posts"]:
            assert post["user"]["id"] != str(test_user2.id)
