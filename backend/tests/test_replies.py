"""
Tests for reply functionality
"""
import pytest
from app.models import Post


class TestReplies:
    """Test suite for reply functionality"""
    
    def test_create_reply_success(self, client, auth_headers, db_session, test_user):
        """Test creating a reply to a post"""
        # Create a post first
        post = Post(
            user_id=test_user.id,
            content="This is a test post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        response = client.post(
            f"/api/v1/posts/{post.id}/reply",
            json={"content": "This is a reply"},
            headers=auth_headers
        )
        
        assert response.status_code == 201
        data = response.json()
        assert data["content"] == "This is a reply"
        assert data["reply_to_id"] == str(post.id)
        assert data["author_username"] == "testuser"
    
    def test_create_reply_increments_counter(self, client, auth_headers, db_session, test_user):
        """Test that creating a reply increments the replies_count on parent post"""
        # Create a post
        post = Post(
            user_id=test_user.id,
            content="Parent post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        initial_count = post.replies_count
        
        # Create reply
        client.post(
            f"/api/v1/posts/{post.id}/reply",
            json={"content": "Reply"},
            headers=auth_headers
        )
        
        # Refresh post and check counter
        db_session.refresh(post)
        assert post.replies_count == initial_count + 1
    
    def test_create_reply_to_nonexistent_post(self, client, auth_headers):
        """Test replying to a post that doesn't exist"""
        fake_id = "00000000-0000-0000-0000-000000000000"
        
        response = client.post(
            f"/api/v1/posts/{fake_id}/reply",
            json={"content": "Reply to nothing"},
            headers=auth_headers
        )
        
        assert response.status_code == 404
    
    def test_create_reply_to_reply_fails(self, client, auth_headers, db_session, test_user):
        """Test that you cannot reply to a reply (only to original posts)"""
        # Create original post
        post = Post(
            user_id=test_user.id,
            content="Original post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        # Create reply
        reply = Post(
            user_id=test_user.id,
            content="First reply",
            reply_to_id=post.id
        )
        db_session.add(reply)
        db_session.commit()
        db_session.refresh(reply)
        
        # Try to reply to reply
        response = client.post(
            f"/api/v1/posts/{reply.id}/reply",
            json={"content": "Reply to reply"},
            headers=auth_headers
        )
        
        assert response.status_code == 400
    
    def test_create_reply_validates_content_length(self, client, auth_headers, db_session, test_user):
        """Test that reply content length is validated"""
        post = Post(
            user_id=test_user.id,
            content="Test post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        # Too long
        response = client.post(
            f"/api/v1/posts/{post.id}/reply",
            json={"content": "x" * 281},
            headers=auth_headers
        )
        assert response.status_code == 422
        
        # Empty
        response = client.post(
            f"/api/v1/posts/{post.id}/reply",
            json={"content": ""},
            headers=auth_headers
        )
        assert response.status_code == 422
    
    def test_create_reply_requires_authentication(self, client, db_session, test_user):
        """Test that creating a reply requires authentication"""
        post = Post(
            user_id=test_user.id,
            content="Test post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        response = client.post(
            f"/api/v1/posts/{post.id}/reply",
            json={"content": "Unauthorized reply"}
        )
        
        assert response.status_code == 401  # 401 Unauthorized (not authenticated)
    
    def test_get_post_replies_success(self, client, auth_headers, db_session, test_user):
        """Test getting replies to a post"""
        # Create post
        post = Post(
            user_id=test_user.id,
            content="Parent post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        # Create replies
        for i in range(3):
            reply = Post(
                user_id=test_user.id,
                content=f"Reply {i+1}",
                reply_to_id=post.id
            )
            db_session.add(reply)
        db_session.commit()
        
        # Get replies
        response = client.get(
            f"/api/v1/posts/{post.id}/replies",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 3
        assert len(data["posts"]) == 3
    
    def test_get_post_replies_pagination(self, client, auth_headers, db_session, test_user):
        """Test pagination when getting replies"""
        # Create post
        post = Post(
            user_id=test_user.id,
            content="Parent post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        # Create 5 replies
        for i in range(5):
            reply = Post(
                user_id=test_user.id,
                content=f"Reply {i+1}",
                reply_to_id=post.id
            )
            db_session.add(reply)
        db_session.commit()
        
        # Get first page
        response = client.get(
            f"/api/v1/posts/{post.id}/replies?page=1&page_size=2",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 5
        assert len(data["posts"]) == 2
        assert data["has_more"] is True
    
    def test_get_replies_for_nonexistent_post(self, client, auth_headers):
        """Test getting replies for a post that doesn't exist"""
        fake_id = "00000000-0000-0000-0000-000000000000"
        
        response = client.get(
            f"/api/v1/posts/{fake_id}/replies",
            headers=auth_headers
        )
        
        assert response.status_code == 404
    
    def test_get_replies_empty(self, client, auth_headers, db_session, test_user):
        """Test getting replies when there are none"""
        post = Post(
            user_id=test_user.id,
            content="Post with no replies"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        response = client.get(
            f"/api/v1/posts/{post.id}/replies",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 0
        assert len(data["posts"]) == 0
    
    def test_reply_with_media_urls(self, client, auth_headers, db_session, test_user):
        """Test creating a reply with media URLs"""
        post = Post(
            user_id=test_user.id,
            content="Parent post"
        )
        db_session.add(post)
        db_session.commit()
        db_session.refresh(post)
        
        response = client.post(
            f"/api/v1/posts/{post.id}/reply",
            json={
                "content": "Reply with image",
                "media_urls": ["https://example.com/image.jpg"]
            },
            headers=auth_headers
        )
        
        assert response.status_code == 201
        data = response.json()
        assert len(data["media_urls"]) == 1
