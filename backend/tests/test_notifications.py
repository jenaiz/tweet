"""
Tests for notifications API
"""
import pytest
from uuid import UUID


class TestNotifications:
    """Tests for notification endpoints"""
    
    def test_get_notifications_empty(self, client, auth_headers):
        """Test getting notifications when there are none"""
        response = client.get(
            "/api/v1/notifications",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert isinstance(data, list)
        assert len(data) == 0
    
    def test_get_notification_stats(self, client, auth_headers):
        """Test getting notification statistics"""
        response = client.get(
            "/api/v1/notifications/stats",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert "total" in data
        assert "unread" in data
        assert data["total"] >= 0
        assert data["unread"] >= 0
    
    def test_mark_all_as_read(self, client, auth_headers):
        """Test marking all notifications as read"""
        response = client.post(
            "/api/v1/notifications/read-all",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert "message" in data
