"""
API routes package
"""
from fastapi import APIRouter
from app.api.routes import auth, oauth, users, posts, social, timeline, search, notifications, upload

api_router = APIRouter(prefix="/api/v1")

# Include routers
api_router.include_router(auth.router)
api_router.include_router(oauth.router)
api_router.include_router(users.router)
api_router.include_router(posts.router)
api_router.include_router(social.router)
api_router.include_router(timeline.router)
api_router.include_router(search.router)
api_router.include_router(notifications.router, prefix="/notifications", tags=["notifications"])
api_router.include_router(upload.router)
