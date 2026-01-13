"""
Tests for repost endpoints
"""
import pytest
from app.models import Post


class TestReposts:
    """Tests for repost functionality"""

    def test_repost_success(self, client, auth_headers, auth_headers2, db_session, test_user2):
        """Test reposting a post"""
        # Create original post
        original_post = Post(
            user_id=test_user2.id,
            content="Original post"
        )
        db_session.add(original_post)
        db_session.commit()

        response = client.post(
            f"/api/v1/posts/{original_post.id}/repost",
            headers=auth_headers  # Different user
        )
        assert response.status_code == 201
        data = response.json()
        assert data["repost_of_id"] == str(original_post.id)
        assert data["content"] == ""

    def test_repost_own_post(self, client, auth_headers, db_session, test_user):
        """Test that user cannot repost their own post"""
        post = Post(
            user_id=test_user.id,
            content="My post"
        )
        db_session.add(post)
        db_session.commit()

        response = client.post(
            f"/api/v1/posts/{post.id}/repost",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "cannot repost your own" in response.json()["detail"].lower()

    def test_repost_duplicate(self, client, auth_headers, db_session, test_user, test_user2):
        """Test that user cannot repost same post twice"""
        # Create original post
        original_post = Post(
            user_id=test_user2.id,
            content="Original post"
        )
        db_session.add(original_post)
        db_session.commit()

        # First repost
        repost = Post(
            user_id=test_user.id,
            content="",
            repost_of_id=original_post.id
        )
        db_session.add(repost)
        db_session.commit()

        # Try to repost again
        response = client.post(
            f"/api/v1/posts/{original_post.id}/repost",
            headers=auth_headers
        )
        assert response.status_code == 400
        assert "already reposted" in response.json()["detail"].lower()

    def test_repost_chain_resolution(self, client, auth_headers, auth_headers2, db_session, test_user, test_user2):
        """Test that reposting a repost points to original"""
        # Create original post
        original_post = Post(
            user_id=test_user2.id,
            content="Original content"
        )
        db_session.add(original_post)
        db_session.commit()

        # Create first repost
        first_repost = Post(
            user_id=test_user.id,
            content="",
            repost_of_id=original_post.id
        )
        db_session.add(first_repost)
        db_session.commit()

        # Repost the repost
        response = client.post(
            f"/api/v1/posts/{first_repost.id}/repost",
            headers=auth_headers2
        )
        assert response.status_code == 201
        data = response.json()
        # Should point to original, not the intermediate repost
        assert data["repost_of_id"] == str(original_post.id)

    def test_delete_repost(self, client, auth_headers, db_session, test_user, test_user2):
        """Test deleting a repost"""
        # Create original and repost
        original_post = Post(
            user_id=test_user2.id,
            content="Original"
        )
        db_session.add(original_post)
        db_session.commit()

        repost = Post(
            user_id=test_user.id,
            content="",
            repost_of_id=original_post.id
        )
        db_session.add(repost)
        db_session.commit()

        response = client.delete(
            f"/api/v1/posts/{original_post.id}/repost",
            headers=auth_headers
        )
        assert response.status_code == 204
