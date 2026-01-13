"""
Tests for posts endpoints
"""
import pytest
from app.models import Post


class TestCreatePost:
    """Tests for creating posts"""

    def test_create_post_success(self, client, auth_headers):
        """Test successful post creation"""
        response = client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "This is a test post"}
        )
        assert response.status_code == 201
        data = response.json()
        assert data["content"] == "This is a test post"
        assert "id" in data
        assert data["replies_count"] == 0
        assert data["likes_count"] == 0

    def test_create_post_with_media(self, client, auth_headers):
        """Test creating post with media"""
        response = client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={
                "content": "Post with image",
                "media_urls": ["https://example.com/image.jpg"]
            }
        )
        assert response.status_code == 201
        data = response.json()
        assert len(data["media_urls"]) == 1

    def test_create_post_no_auth(self, client):
        """Test creating post without authentication"""
        response = client.post(
            "/api/v1/posts",
            json={"content": "This should fail"}
        )
        assert response.status_code == 401

    def test_create_post_empty_content(self, client, auth_headers):
        """Test creating post with empty content"""
        response = client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": ""}
        )
        assert response.status_code == 422

    def test_create_post_too_long(self, client, auth_headers):
        """Test creating post exceeding 280 chars"""
        long_content = "a" * 281
        response = client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": long_content}
        )
        assert response.status_code == 422


class TestGetPost:
    """Tests for retrieving posts"""

    def test_get_post_success(self, client, auth_headers, db_session, test_user):
        """Test getting a single post"""
        # Create a post first
        post = Post(
            user_id=test_user.id,
            content="Test post to retrieve"
        )
        db_session.add(post)
        db_session.commit()

        response = client.get(
            f"/api/v1/posts/{post.id}",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["content"] == "Test post to retrieve"

    def test_get_nonexistent_post(self, client, auth_headers):
        """Test getting a post that doesn't exist"""
        fake_id = "00000000-0000-0000-0000-000000000000"
        response = client.get(
            f"/api/v1/posts/{fake_id}",
            headers=auth_headers
        )
        assert response.status_code == 404


class TestDeletePost:
    """Tests for deleting posts"""

    def test_delete_own_post(self, client, auth_headers, db_session, test_user):
        """Test deleting own post"""
        post = Post(
            user_id=test_user.id,
            content="Post to delete"
        )
        db_session.add(post)
        db_session.commit()

        response = client.delete(
            f"/api/v1/posts/{post.id}",
            headers=auth_headers
        )
        assert response.status_code == 204

        # Verify post is soft deleted
        db_session.refresh(post)
        assert post.is_deleted is True

    def test_delete_other_user_post(self, client, auth_headers, auth_headers2, db_session, test_user2):
        """Test deleting another user's post"""
        post = Post(
            user_id=test_user2.id,
            content="Someone else's post"
        )
        db_session.add(post)
        db_session.commit()

        response = client.delete(
            f"/api/v1/posts/{post.id}",
            headers=auth_headers  # Using test_user's token
        )
        assert response.status_code == 403


class TestReply:
    """Tests for replying to posts"""

    def test_create_reply_success(self, client, auth_headers, db_session, test_user):
        """Test creating a reply"""
        # Create parent post
        parent_post = Post(
            user_id=test_user.id,
            content="Original post"
        )
        db_session.add(parent_post)
        db_session.commit()

        # Create reply
        response = client.post(
            f"/api/v1/posts/{parent_post.id}/reply",
            headers=auth_headers,
            json={"content": "This is a reply"}
        )
        assert response.status_code == 201
        data = response.json()
        assert data["content"] == "This is a reply"
        assert data["reply_to_id"] == str(parent_post.id)

    def test_get_replies(self, client, auth_headers, db_session, test_user):
        """Test getting replies to a post"""
        # Create parent post
        parent_post = Post(
            user_id=test_user.id,
            content="Original post"
        )
        db_session.add(parent_post)
        db_session.commit()

        # Create replies
        reply1 = Post(
            user_id=test_user.id,
            content="First reply",
            reply_to_id=parent_post.id
        )
        reply2 = Post(
            user_id=test_user.id,
            content="Second reply",
            reply_to_id=parent_post.id
        )
        db_session.add_all([reply1, reply2])
        db_session.commit()

        response = client.get(
            f"/api/v1/posts/{parent_post.id}/replies",
            headers=auth_headers
        )
        assert response.status_code == 200
        data = response.json()
        assert data["total"] >= 2
