"""
Tests for likes endpoints
"""
import pytest
from app.models import Post, Like


class TestLikes:
    """Tests for like/unlike functionality"""

    def test_like_post_success(self, client, auth_headers, db_session, test_user):
        """Test liking a post"""
        # Create a post
        post = Post(
            user_id=test_user.id,
            content="Post to like"
        )
        db_session.add(post)
        db_session.commit()

        response = client.post(
            f"/api/v1/posts/{post.id}/like",
            headers=auth_headers
        )
        assert response.status_code == 200
        
        # Verify like was created
        like = db_session.query(Like).filter(
            Like.post_id == post.id,
            Like.user_id == test_user.id
        ).first()
        assert like is not None

    def test_unlike_post_success(self, client, auth_headers, db_session, test_user):
        """Test unliking a post"""
        # Create post and like
        post = Post(
            user_id=test_user.id,
            content="Post to unlike"
        )
        db_session.add(post)
        db_session.commit()

        like = Like(
            user_id=test_user.id,
            post_id=post.id
        )
        db_session.add(like)
        db_session.commit()

        response = client.delete(
            f"/api/v1/posts/{post.id}/unlike",
            headers=auth_headers
        )
        assert response.status_code == 200

    def test_like_nonexistent_post(self, client, auth_headers):
        """Test liking a post that doesn't exist"""
        fake_id = "00000000-0000-0000-0000-000000000000"
        response = client.post(
            f"/api/v1/posts/{fake_id}/like",
            headers=auth_headers
        )
        assert response.status_code == 404

    def test_like_no_auth(self, client, db_session, test_user):
        """Test liking without authentication"""
        post = Post(
            user_id=test_user.id,
            content="Post"
        )
        db_session.add(post)
        db_session.commit()

        response = client.post(f"/api/v1/posts/{post.id}/like")
        assert response.status_code == 401
