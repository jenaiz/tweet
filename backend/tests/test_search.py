"""
Tests for search endpoints (hashtags, trending, and hashtag posts).
"""
import pytest
from fastapi import status


class TestHashtagSearch:
    """Tests for hashtag search endpoint."""

    def test_search_hashtags_unauthorized(self, client):
        """Test that hashtag search works without authentication."""
        response = client.get("/api/v1/search/hashtags?q=python")
        assert response.status_code == status.HTTP_200_OK

    def test_search_hashtags_with_results(self, client, test_user, auth_headers):
        """Test searching for hashtags that exist."""
        # Create posts with hashtags
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Testing #Python and #FastAPI"}
        )
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Love #Python programming"}
        )
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Working on #Django project"}
        )

        # Search for "py" (should match Python)
        response = client.get("/api/v1/search/hashtags?q=py")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        
        assert isinstance(data, list)
        assert len(data) > 0
        
        # Find python hashtag
        python_tag = next((tag for tag in data if tag["tag"] == "python"), None)
        assert python_tag is not None
        assert python_tag["usage_count"] == 2

    def test_search_hashtags_case_insensitive(self, client, test_user, auth_headers):
        """Test that hashtag search is case insensitive."""
        # Create post with hashtag
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Testing #Python"}
        )

        # Search with different cases
        response1 = client.get("/api/v1/search/hashtags?q=python")
        response2 = client.get("/api/v1/search/hashtags?q=PYTHON")
        response3 = client.get("/api/v1/search/hashtags?q=Python")

        assert response1.status_code == status.HTTP_200_OK
        assert response2.status_code == status.HTTP_200_OK
        assert response3.status_code == status.HTTP_200_OK
        
        # All should return the same result
        assert len(response1.json()) == len(response2.json()) == len(response3.json())

    def test_search_hashtags_partial_match(self, client, test_user, auth_headers):
        """Test that hashtag search supports partial matching."""
        # Create posts with related hashtags
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Testing #Python #PythonProgramming #PythonDev"}
        )

        # Search with partial query
        response = client.get("/api/v1/search/hashtags?q=python")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        
        # Should find all hashtags starting with "python"
        tags = [tag["tag"] for tag in data]
        assert "python" in tags
        assert "pythonprogramming" in tags
        assert "pythondev" in tags

    def test_search_hashtags_no_results(self, client):
        """Test searching for non-existent hashtags."""
        response = client.get("/api/v1/search/hashtags?q=nonexistenttag")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data == []

    def test_search_hashtags_with_limit(self, client, test_user, auth_headers):
        """Test hashtag search with custom limit."""
        # Create multiple hashtags
        for i in range(5):
            client.post(
                "/api/v1/posts",
                headers=auth_headers,
                json={"content": f"Testing #tag{i}"}
            )

        # Search with limit of 3
        response = client.get("/api/v1/search/hashtags?q=tag&limit=3")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert len(data) <= 3

    def test_search_hashtags_empty_query(self, client):
        """Test hashtag search with empty query."""
        response = client.get("/api/v1/search/hashtags?q=")
        # Empty query returns validation error (422)
        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY


class TestTrendingHashtags:
    """Tests for trending hashtags endpoint."""

    def test_trending_hashtags_unauthorized(self, client):
        """Test that trending hashtags work without authentication."""
        response = client.get("/api/v1/search/trending")
        assert response.status_code == status.HTTP_200_OK

    def test_trending_hashtags_empty(self, client):
        """Test trending hashtags when no hashtags exist."""
        response = client.get("/api/v1/search/trending")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert isinstance(data, list)

    def test_trending_hashtags_ordered_by_usage(self, client, test_user, auth_headers):
        """Test that trending hashtags are ordered by usage count."""
        # Create posts with different hashtags
        # #Python used 3 times
        client.post("/api/v1/posts", headers=auth_headers, 
                   json={"content": "Post 1 #Python"})
        client.post("/api/v1/posts", headers=auth_headers,
                   json={"content": "Post 2 #Python"})
        client.post("/api/v1/posts", headers=auth_headers,
                   json={"content": "Post 3 #Python"})
        
        # #FastAPI used 2 times
        client.post("/api/v1/posts", headers=auth_headers,
                   json={"content": "Post 4 #FastAPI"})
        client.post("/api/v1/posts", headers=auth_headers,
                   json={"content": "Post 5 #FastAPI"})
        
        # #Django used 1 time
        client.post("/api/v1/posts", headers=auth_headers,
                   json={"content": "Post 6 #Django"})

        response = client.get("/api/v1/search/trending")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()

        # Should be ordered by usage count (descending)
        assert len(data) >= 3
        tags = [item["tag"] for item in data]
        counts = [item["usage_count"] for item in data]
        
        # Python should be first (most used)
        assert tags[0] == "python"
        assert counts[0] == 3
        
        # FastAPI should be second
        assert tags[1] == "fastapi"
        assert counts[1] == 2
        
        # Django should be third
        assert tags[2] == "django"
        assert counts[2] == 1
        
        # Verify descending order
        assert counts == sorted(counts, reverse=True)

    def test_trending_hashtags_with_limit(self, client, test_user, auth_headers):
        """Test trending hashtags with custom limit."""
        # Create multiple hashtags
        for i in range(5):
            client.post(
                "/api/v1/posts",
                headers=auth_headers,
                json={"content": f"Post with #tag{i}"}
            )

        # Get trending with limit of 3
        response = client.get("/api/v1/search/trending?limit=3")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert len(data) <= 3

    def test_trending_hashtags_default_limit(self, client, test_user, auth_headers):
        """Test that trending hashtags have a default limit."""
        # Create many hashtags (more than default limit)
        for i in range(15):
            client.post(
                "/api/v1/posts",
                headers=auth_headers,
                json={"content": f"Post with #hashtag{i}"}
            )

        response = client.get("/api/v1/search/trending")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        # Default limit is 10
        assert len(data) <= 10


class TestHashtagPosts:
    """Tests for hashtag posts endpoint."""

    def test_hashtag_posts_unauthorized(self, client, test_user, auth_headers):
        """Test that hashtag posts work without authentication."""
        # Create a post with hashtag
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Test post #Python"}
        )
        
        # Access without auth
        response = client.get("/api/v1/search/hashtags/python/posts")
        assert response.status_code == status.HTTP_200_OK

    def test_hashtag_posts_not_found(self, client):
        """Test getting posts for non-existent hashtag."""
        response = client.get("/api/v1/search/hashtags/nonexistenttag/posts")
        # Returns 200 with empty posts list instead of 404
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["posts"] == []
        assert data["total"] == 0

    def test_hashtag_posts_success(self, client, test_user, auth_headers):
        """Test getting posts for an existing hashtag."""
        # Create posts with the hashtag
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "First post about #Python"}
        )
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Second post about #Python programming"}
        )
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Post about #Django"}  # Different hashtag
        )

        response = client.get("/api/v1/search/hashtags/python/posts")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()

        assert "posts" in data
        assert "total" in data
        assert "page" in data
        assert "page_size" in data
        
        assert data["total"] == 2
        assert len(data["posts"]) == 2
        assert all("#Python" in post["content"] or "#python" in post["content"] 
                  for post in data["posts"])

    def test_hashtag_posts_case_insensitive(self, client, test_user, auth_headers):
        """Test that hashtag posts search is case insensitive."""
        # Create post with hashtag
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Testing #Python"}
        )

        # Search with different cases
        response1 = client.get("/api/v1/search/hashtags/python/posts")
        response2 = client.get("/api/v1/search/hashtags/PYTHON/posts")
        response3 = client.get("/api/v1/search/hashtags/Python/posts")

        assert response1.status_code == status.HTTP_200_OK
        assert response2.status_code == status.HTTP_200_OK
        assert response3.status_code == status.HTTP_200_OK
        
        # All should return the same results
        assert response1.json()["total"] == response2.json()["total"] == response3.json()["total"]

    def test_hashtag_posts_pagination(self, client, test_user, auth_headers):
        """Test pagination for hashtag posts."""
        # Create multiple posts with the same hashtag
        for i in range(25):
            client.post(
                "/api/v1/posts",
                headers=auth_headers,
                json={"content": f"Post {i} about #Python"}
            )

        # Get first page (default page_size=20)
        response1 = client.get("/api/v1/search/hashtags/python/posts?page=1&page_size=20")
        assert response1.status_code == status.HTTP_200_OK
        data1 = response1.json()
        assert len(data1["posts"]) == 20
        assert data1["total"] == 25
        assert data1["page"] == 1

        # Get second page
        response2 = client.get("/api/v1/search/hashtags/python/posts?page=2&page_size=20")
        assert response2.status_code == status.HTTP_200_OK
        data2 = response2.json()
        assert len(data2["posts"]) == 5
        assert data2["total"] == 25
        assert data2["page"] == 2

        # Verify different posts on different pages
        post_ids_page1 = {post["id"] for post in data1["posts"]}
        post_ids_page2 = {post["id"] for post in data2["posts"]}
        assert len(post_ids_page1 & post_ids_page2) == 0  # No overlap

    def test_hashtag_posts_custom_page_size(self, client, test_user, auth_headers):
        """Test custom page size for hashtag posts."""
        # Create multiple posts
        for i in range(15):
            client.post(
                "/api/v1/posts",
                headers=auth_headers,
                json={"content": f"Post {i} #Testing"}
            )

        # Get with custom page size
        response = client.get("/api/v1/search/hashtags/testing/posts?page_size=5")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert len(data["posts"]) == 5
        assert data["page_size"] == 5

    def test_hashtag_posts_ordered_by_created_at(self, client, test_user, auth_headers):
        """Test that hashtag posts are ordered by creation time (newest first)."""
        import time
        
        # Create posts with small delays
        post_contents = ["First #TestTag", "Second #TestTag", "Third #TestTag"]
        for content in post_contents:
            client.post("/api/v1/posts", headers=auth_headers, json={"content": content})
            time.sleep(0.1)  # Small delay to ensure different timestamps

        response = client.get("/api/v1/search/hashtags/testtag/posts")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()

        posts = data["posts"]
        # Newest post should be first
        assert "Third" in posts[0]["content"]
        assert "Second" in posts[1]["content"]
        assert "First" in posts[2]["content"]

    def test_hashtag_posts_include_user_info(self, client, test_user, auth_headers):
        """Test that hashtag posts include user information."""
        # Create post with hashtag
        client.post(
            "/api/v1/posts",
            headers=auth_headers,
            json={"content": "Test post #Python"}
        )

        response = client.get("/api/v1/search/hashtags/python/posts")
        assert response.status_code == status.HTTP_200_OK
        data = response.json()

        post = data["posts"][0]
        # The endpoint returns author_* fields instead of nested user object
        assert "author_username" in post
        assert "author_display_name" in post
        assert post["author_username"] == test_user.username
