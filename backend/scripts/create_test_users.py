"""
Create test users for development
"""
import sys
import os
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from sqlalchemy.orm import Session
from app.database import SessionLocal
from app.models import User, Profile
import hashlib
import uuid
from datetime import datetime

def hash_password(password: str) -> str:
    """Simple password hashing for test users"""
    # In production, use bcrypt. For test data, this is sufficient.
    from passlib.hash import bcrypt
    return bcrypt.hash(password)

test_users = [
    {
        "email": "alice@example.com",
        "username": "alice",
        "password": "Alice123456",
        "display_name": "Alice Johnson",
        "bio": "Software engineer 👩‍💻 | Coffee lover ☕"
    },
    {
        "email": "bob@example.com",
        "username": "bob",
        "password": "Bob123456",
        "display_name": "Bob Smith",
        "bio": "Product designer 🎨 | UI/UX enthusiast"
    },
    {
        "email": "carol@example.com",
        "username": "carol",
        "password": "Carol123456",
        "display_name": "Carol Martinez",
        "bio": "Tech entrepreneur 🚀 | Building the future"
    },
    {
        "email": "david@example.com",
        "username": "david",
        "password": "David123456",
        "display_name": "David Chen",
        "bio": "Full-stack developer 💻 | Open source contributor"
    },
    {
        "email": "emma@example.com",
        "username": "emma",
        "password": "Emma123456",
        "display_name": "Emma Wilson",
        "bio": "Data scientist 📊 | ML researcher"
    },
]

def create_test_users():
    """Create test users in the database"""
    db = SessionLocal()
    
    try:
        print("Creating test users...")
        
        for user_data in test_users:
            # Check if user already exists
            existing = db.query(User).filter(
                (User.email == user_data["email"]) | 
                (User.username == user_data["username"])
            ).first()
            
            if existing:
                print(f"  ⏭️  User {user_data['username']} already exists, skipping")
                continue
            
            # Create user
            user = User(
                email=user_data["email"],
                username=user_data["username"],
                password_hash=hash_password(user_data["password"]),
                is_active=True,
                is_verified=False
            )
            db.add(user)
            db.flush()  # Get user.id
            
            # Create profile
            profile = Profile(
                user_id=user.id,
                display_name=user_data["display_name"],
                bio=user_data["bio"]
            )
            db.add(profile)
            db.commit()
            
            print(f"  ✅ Created user: {user_data['username']} ({user_data['email']})")
        
        print("\n✨ Test users created successfully!")
        print("\nYou can now login with any of these accounts:")
        for user in test_users:
            print(f"  - {user['username']} / {user['password']}")
        
    except Exception as e:
        print(f"❌ Error creating test users: {e}")
        import traceback
        traceback.print_exc()
        db.rollback()
    finally:
        db.close()

if __name__ == "__main__":
    create_test_users()
