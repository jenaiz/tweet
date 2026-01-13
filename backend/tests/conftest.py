"""
Test fixtures and configuration
"""
import os
import pytest
import uuid
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, event, TypeDecorator, CHAR, text
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool
from sqlalchemy.dialects.postgresql import UUID

from app.main import app
from app.database import Base, get_db
from app.models import User, Profile
from app.utils.password import hash_password


# Custom UUID type for SQLite compatibility
class GUID(TypeDecorator):
    """Platform-independent GUID type.
    Uses PostgreSQL's UUID type, otherwise uses CHAR(36), storing as stringified hex values.
    """
    impl = CHAR
    cache_ok = True

    def load_dialect_impl(self, dialect):
        if dialect.name == 'postgresql':
            return dialect.type_descriptor(UUID())
        else:
            return dialect.type_descriptor(CHAR(36))

    def process_bind_param(self, value, dialect):
        if value is None:
            return value
        elif dialect.name == 'postgresql':
            return str(value)
        else:
            if isinstance(value, uuid.UUID):
                return str(value)
            else:
                return str(value)

    def process_result_value(self, value, dialect):
        if value is None:
            return value
        else:
            if isinstance(value, uuid.UUID):
                return value
            else:
                return uuid.UUID(value)


# Use PostgreSQL for tests if available, otherwise SQLite
TEST_DATABASE_URL = os.getenv(
    "TEST_DATABASE_URL",
    "postgresql://postgres:postgres@localhost:5432/tweet_db_test"
)

# Check if we can connect to PostgreSQL
use_postgres = False
try:
    test_engine = create_engine(TEST_DATABASE_URL)
    with test_engine.connect() as conn:
        conn.execute(text("SELECT 1"))
    use_postgres = True
    test_engine.dispose()
    print("\n✓ Using PostgreSQL for tests")
except Exception as e:
    print(f"\n⚠ PostgreSQL not available ({str(e)}), falling back to SQLite")
    TEST_DATABASE_URL = "sqlite:///:memory:"

# Create engine based on available database
if use_postgres:
    engine = create_engine(TEST_DATABASE_URL, echo=False)
else:
    engine = create_engine(
        TEST_DATABASE_URL,
        connect_args={"check_same_thread": False},
        poolclass=StaticPool,
    )
    
    # Register UUID adapter for SQLite
    @event.listens_for(engine, "connect")
    def set_sqlite_pragma(dbapi_conn, connection_record):
        """Configure SQLite connection"""
        cursor = dbapi_conn.cursor()
        cursor.execute("PRAGMA foreign_keys=ON")
        cursor.close()
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


@pytest.fixture(scope="function")
def db_session():
    """Create a fresh database for each test"""
    # Create all tables
    Base.metadata.create_all(bind=engine)
    
    db = TestingSessionLocal()
    try:
        yield db
    finally:
        db.close()
        # Clean up: drop all tables after test
        if use_postgres:
            # For PostgreSQL, we need to drop tables in the correct order due to foreign keys
            db.rollback()
            Base.metadata.drop_all(bind=engine)
        else:
            # For SQLite, simple drop is fine
            Base.metadata.drop_all(bind=engine)


@pytest.fixture(scope="function")
def client(db_session):
    """Create a test client with test database"""
    def override_get_db():
        try:
            yield db_session
        finally:
            pass
    
    app.dependency_overrides[get_db] = override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()


@pytest.fixture
def test_user(db_session):
    """Create a test user"""
    user = User(
        email="test@example.com",
        username="testuser",
        password_hash=hash_password("testpass123")
    )
    db_session.add(user)
    db_session.commit()
    db_session.refresh(user)
    
    # Create profile
    profile = Profile(
        user_id=user.id,
        display_name="Test User",
        bio="Test bio"
    )
    db_session.add(profile)
    db_session.commit()
    
    return user


@pytest.fixture
def test_user2(db_session):
    """Create a second test user"""
    user = User(
        email="test2@example.com",
        username="testuser2",
        password_hash=hash_password("testpass123")
    )
    db_session.add(user)
    db_session.commit()
    db_session.refresh(user)
    
    # Create profile
    profile = Profile(
        user_id=user.id,
        display_name="Test User 2",
        bio="Test bio 2"
    )
    db_session.add(profile)
    db_session.commit()
    
    return user


@pytest.fixture
def auth_headers(client, test_user):
    """Get authentication headers for test user"""
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "test@example.com", "password": "testpass123"}
    )
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}


@pytest.fixture
def auth_headers2(client, test_user2):
    """Get authentication headers for second test user"""
    response = client.post(
        "/api/v1/auth/login",
        json={"email": "test2@example.com", "password": "testpass123"}
    )
    token = response.json()["access_token"]
    return {"Authorization": f"Bearer {token}"}
