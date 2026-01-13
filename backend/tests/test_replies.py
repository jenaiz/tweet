"""
Tests for reply functionality
"""
import pytest
import uuid
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from app.main import app
from app.database import Base, get_db
from app.models import User, Profile, Post
from app.utils.password import hash_password

# Create in-memory SQLite database for testing
SQLALCHEMY_DATABASE_URL = "sqlite:///:memory:"

engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={"check_same_thread": False},
    poolclass=StaticPool,
)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


def override_get_db():
    """Override database dependency for testing"""
    try:
        db = TestingSessionLocal()
        yield db
    finally:
        db.close()


app.dependency_overrides[get_db] = override_get_db

client = TestClient(app)


@pytest.fixture(autouse=True)
def setup_database():
    """Create all tables before each test and drop after"""
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)


@pytest.fixture
def test_user():
    """Create a test user"""
    db = TestingSessionLocal()
    
    # Create user with UUID
    user_id = uuid.uuid4()
    user = User(
        id=user_id,
        email="test@example.com",
        username="testuser",
        password_hash=hash_password("Test123456")
    )
    db.add(user)
    db.commit()
    db.refresh(user)
    
    # Create profile
    profile = Profile(
        user_id=user_id,
        display_name="Test User",
        bio="Test bio"
    )
    db.add(profile)
    db.commit()
    
    db.close()
    return user


@pytest.fixture
def auth_headers(test_user):
    """Get authentication headers for test user"""
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "test@example.com", "password": "Test123456"}
    )
    assert response.status_code == 200
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture
def test_post(test_user, auth_headers):
    """Create a test post"""
    response = client.post(
        "/api/v1/posts/",
        json={"content": "This is a test post"},
        headers=auth_headers
    )
    assert response.status_code == 201
    return response.json()


class TestReplies:
    """Test suite for reply functionality"""
    
    def test_create_reply_success(self, test_post, auth_headers):
        """Test creating a reply to a post"""
        post_id = test_post["id"]
        
        response = client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={"content": "This is a reply"},
            headers=auth_headers
        )
        
        assert response.status_code == 201
        data = response.json()
        assert data["content"] == "This is a reply"
        assert data["reply_to_id"] == post_id
        assert data["author_username"] == "testuser"
    
    def test_create_reply_increments_counter(self, test_post, auth_headers):
        """Test that creating a reply increments the parent post's reply counter"""
        post_id = test_post["id"]
        
        # Create first reply
        client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={"content": "Reply 1"},
            headers=auth_headers
        )
        
        # Create second reply
        client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={"content": "Reply 2"},
            headers=auth_headers
        )
        
        # Get the original post and check counter
        response = client.get(
            f"/api/v1/posts/{post_id}",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["replies_count"] == 2
    
    def test_create_reply_to_nonexistent_post(self, auth_headers):
        """Test creating a reply to a post that doesn't exist"""
        fake_id = "00000000-0000-0000-0000-000000000000"
        
        response = client.post(
            f"/api/v1/posts/{fake_id}/reply",
            json={"content": "This should fail"},
            headers=auth_headers
        )
        
        assert response.status_code == 404
        assert "not found" in response.json()["detail"].lower()
    
    def test_create_reply_to_reply_fails(self, test_post, auth_headers):
        """Test that creating a reply to a reply fails (only 1 level deep)"""
        post_id = test_post["id"]
        
        # Create first reply
        reply_response = client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={"content": "First reply"},
            headers=auth_headers
        )
        assert reply_response.status_code == 201
        reply_id = reply_response.json()["id"]
        
        # Try to reply to the reply (should fail)
        response = client.post(
            f"/api/v1/posts/{reply_id}/reply",
            json={"content": "Reply to reply"},
            headers=auth_headers
        )
        
        assert response.status_code == 400
        assert "cannot reply to a reply" in response.json()["detail"].lower()
    
    def test_create_reply_validates_content_length(self, test_post, auth_headers):
        """Test that reply content is validated (max 280 chars)"""
        post_id = test_post["id"]
        long_content = "x" * 281
        
        response = client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={"content": long_content},
            headers=auth_headers
        )
        
        assert response.status_code == 422  # Validation error
    
    def test_create_reply_requires_authentication(self, test_post):
        """Test that creating a reply requires authentication"""
        post_id = test_post["id"]
        
        response = client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={"content": "This should fail"}
        )
        
        assert response.status_code == 401
    
    def test_get_post_replies_success(self, test_post, auth_headers):
        """Test getting replies to a post"""
        post_id = test_post["id"]
        
        # Create multiple replies
        for i in range(3):
            client.post(
                f"/api/v1/posts/{post_id}/reply",
                json={"content": f"Reply {i+1}"},
                headers=auth_headers
            )
        
        # Get replies
        response = client.get(
            f"/api/v1/posts/{post_id}/replies",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 3
        assert len(data["posts"]) == 3
        assert data["posts"][0]["content"] == "Reply 1"  # Oldest first
        assert data["posts"][2]["content"] == "Reply 3"
    
    def test_get_post_replies_pagination(self, test_post, auth_headers):
        """Test pagination when getting replies"""
        post_id = test_post["id"]
        
        # Create 5 replies
        for i in range(5):
            client.post(
                f"/api/v1/posts/{post_id}/reply",
                json={"content": f"Reply {i+1}"},
                headers=auth_headers
            )
        
        # Get first page (2 items)
        response = client.get(
            f"/api/v1/posts/{post_id}/replies?page=1&page_size=2",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 5
        assert len(data["posts"]) == 2
        assert data["has_more"] is True
        assert data["page"] == 1
        
        # Get second page
        response = client.get(
            f"/api/v1/posts/{post_id}/replies?page=2&page_size=2",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert len(data["posts"]) == 2
        assert data["page"] == 2
    
    def test_get_replies_for_nonexistent_post(self, auth_headers):
        """Test getting replies for a post that doesn't exist"""
        fake_id = "00000000-0000-0000-0000-000000000000"
        
        response = client.get(
            f"/api/v1/posts/{fake_id}/replies",
            headers=auth_headers
        )
        
        assert response.status_code == 404
    
    def test_get_replies_empty(self, test_post, auth_headers):
        """Test getting replies when there are none"""
        post_id = test_post["id"]
        
        response = client.get(
            f"/api/v1/posts/{post_id}/replies",
            headers=auth_headers
        )
        
        assert response.status_code == 200
        data = response.json()
        assert data["total"] == 0
        assert len(data["posts"]) == 0
        assert data["has_more"] is False
    
    def test_reply_with_media_urls(self, test_post, auth_headers):
        """Test creating a reply with media URLs"""
        post_id = test_post["id"]
        
        response = client.post(
            f"/api/v1/posts/{post_id}/reply",
            json={
                "content": "Reply with image",
                "media_urls": ["https://example.com/image.jpg"]
            },
            headers=auth_headers
        )
        
        assert response.status_code == 201
        data = response.json()
        assert data["content"] == "Reply with image"
        assert len(data["media_urls"]) == 1
        assert data["media_urls"][0] == "https://example.com/image.jpg"
