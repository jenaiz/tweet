"""
Tests for follow/unfollow endpoints
"""
import pytest
from app.models import Follow


class TestFollows:
    """Tests for follow functionality"""

    def test_follow_user_success(self, client, auth_headers, test_user, test_user2):
        """Test following another user"""
        response = client.post(
            f"/api/v1/social/follow/{test_user2.username}",
            headers=auth_headers
        )
        assert response.status_code == 200

    def test_unfollow_user_success(self, client, auth_headers, db_session, test_user, test_user2):
        """Test unfollowing a user"""
        # Create follow first
        follow = Follow(
            follower_id=test_user.id,
            following_id=test_user2.id
        )
        db_session.add(follow)
        db_session.commit()

        response = client.delete(
            f"/api/v1/social/follow/{test_user2.username}",
            headers=auth_headers
        )
        assert response.status_code == 204

    def test_follow_self(self, client, auth_headers, test_user):
        """Test that user cannot follow themselves"""
        response = client.post(
            f"/api/v1/social/follow/{test_user.username}",
            headers=auth_headers
        )
        assert response.status_code == 400

    def test_follow_nonexistent_user(self, client, auth_headers):
        """Test following a user that doesn't exist"""
        response = client.post(
            "/api/v1/social/follow/nonexistentuser",
            headers=auth_headers
        )
        assert response.status_code == 404

    def test_get_followers(self, client, auth_headers, db_session, test_user, test_user2):
        """Test getting list of followers"""
        # Create follow
        follow = Follow(
            follower_id=test_user2.id,
            following_id=test_user.id
        )
        db_session.add(follow)
        db_session.commit()

        response = client.get(
            f"/api/v1/social/followers/{test_user.username}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 1

    def test_get_following(self, client, auth_headers, db_session, test_user, test_user2):
        """Test getting list of users being followed"""
        # Create follow
        follow = Follow(
            follower_id=test_user.id,
            following_id=test_user2.id
        )
        db_session.add(follow)
        db_session.commit()

        response = client.get(
            f"/api/v1/social/following/{test_user.username}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 1
