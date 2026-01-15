"""
Post endpoints
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.orm import Session

from app.database import get_db
from app.models import User, Post
from app.schemas.post import PostCreate, PostResponse, PostListResponse, RepostCreate, ReplyCreate
from app.dependencies import get_current_user
from app.services.post_service import PostService
from app.services.like_service import LikeService

router = APIRouter(prefix="/posts", tags=["Posts"])


def _post_to_response(post: Post, user: User, profile, current_user_id: str = None, db: Session = None) -> PostResponse:
    """Convert Post model to PostResponse schema"""
    # media_urls is already a list from PostgreSQL ARRAY(String), no need to parse JSON
    media_urls = post.media_urls if post.media_urls else None
    
    # Check if post is liked by current user
    is_liked = False
    if current_user_id and db:
        is_liked = LikeService.is_post_liked_by_user(db, current_user_id, str(post.id))
    
    # If this is a repost, fetch the original post
    reposted_post = None
    if post.repost_of_id and db:
        original_post, original_user, original_profile = PostService.get_post_with_author(db, str(post.repost_of_id))
        if original_post and not original_post.is_deleted:
            # If the original is also a repost, follow the chain to the actual original
            while original_post.repost_of_id:
                actual_original, actual_user, actual_profile = PostService.get_post_with_author(db, str(original_post.repost_of_id))
                if actual_original and not actual_original.is_deleted:
                    original_post, original_user, original_profile = actual_original, actual_user, actual_profile
                else:
                    break
            # Now convert the final original post (without recursion for its reposts)
            # This prevents infinite loops and ensures we show the actual content
            # media_urls is already a list from PostgreSQL ARRAY(String)
            media_urls_original = original_post.media_urls if original_post.media_urls else None
            is_liked_original = False
            if current_user_id:
                is_liked_original = LikeService.is_post_liked_by_user(db, current_user_id, str(original_post.id))
            
            reposted_post = PostResponse(
                id=str(original_post.id),
                user_id=str(original_post.user_id),
                content=original_post.content,
                media_urls=media_urls_original,
                reply_to_id=str(original_post.reply_to_id) if original_post.reply_to_id else None,
                repost_of_id=None,  # Don't include nested repost info
                likes_count=original_post.likes_count,
                reposts_count=original_post.reposts_count,
                replies_count=original_post.replies_count,
                views_count=original_post.views_count,
                created_at=original_post.created_at,
                updated_at=original_post.updated_at,
                author_username=original_user.username,
                author_display_name=original_profile.display_name,
                author_avatar_url=original_profile.user.avatar_url,
                author_is_verified=original_user.is_verified,
                is_liked_by_user=is_liked_original,
                reposted_post=None  # Don't nest further
            )
    
    return PostResponse(
        id=str(post.id),
        user_id=str(post.user_id),
        content=post.content,
        media_urls=media_urls,
        reply_to_id=str(post.reply_to_id) if post.reply_to_id else None,
        repost_of_id=str(post.repost_of_id) if post.repost_of_id else None,
        likes_count=post.likes_count,
        reposts_count=post.reposts_count,
        replies_count=post.replies_count,
        views_count=post.views_count,
        created_at=post.created_at,
        updated_at=post.updated_at,
        author_username=user.username,
        author_display_name=profile.display_name,
        author_avatar_url=user.avatar_url,
        author_is_verified=user.is_verified,
        is_liked_by_user=is_liked,
        reposted_post=reposted_post
    )


@router.post("/", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
async def create_post(
    post_data: PostCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Create a new post (tweet)
    
    - **content**: Post content (1-280 characters)
    - **media_urls**: Optional list of media URLs (max 4)
    - **reply_to_id**: Optional ID of post being replied to
    """
    # Validate reply_to_id if provided
    if post_data.reply_to_id:
        parent_post = PostService.get_post_by_id(db, post_data.reply_to_id)
        if not parent_post or parent_post.is_deleted:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Parent post not found"
            )
    
    # Create post
    post = PostService.create_post(
        db=db,
        user_id=str(current_user.id),
        content=post_data.content,
        media_urls=post_data.media_urls,
        reply_to_id=post_data.reply_to_id
    )
    
    # Get author info
    from app.models import Profile
    profile = db.query(Profile).filter(Profile.user_id == current_user.id).first()
    
    return _post_to_response(post, current_user, profile, str(current_user.id), db)


@router.get("/{post_id}", response_model=PostResponse)
async def get_post(
    post_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get a single post by ID
    """
    post, user, profile = PostService.get_post_with_author(db, post_id)
    
    if not post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    return _post_to_response(post, user, profile, str(current_user.id), db)


@router.delete("/{post_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_post(
    post_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Delete a post (soft delete)
    
    Only the post author can delete their own posts.
    """
    try:
        PostService.delete_post(db, post_id, str(current_user.id))
    except LookupError:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    except PermissionError:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You don't have permission to delete this post"
        )
    except ValueError:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid post ID format"
        )
    
    return None


@router.get("/users/{username}", response_model=PostListResponse)
async def get_user_posts(
    username: str,
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    include_replies: bool = Query(True, description="Include reply posts"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get posts by a specific user
    
    - **username**: Username to get posts for
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    - **include_replies**: Whether to include reply posts
    
    Returns posts ordered by creation time (newest first).
    """
    results, total = PostService.get_user_posts(
        db=db,
        username=username,
        page=page,
        page_size=page_size,
        include_replies=include_replies
    )
    
    if not results and page == 1:
        # Check if user exists
        from app.models import User as UserModel
        user = db.query(UserModel).filter(UserModel.username == username).first()
        if not user:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"User @{username} not found"
            )
    
    posts = [
        _post_to_response(post, user, profile, str(current_user.id), db)
        for post, user, profile in results
    ]
    
    has_more = (page * page_size) < total
    
    return PostListResponse(
        posts=posts,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )


@router.post("/repost", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
async def create_repost(
    repost_data: RepostCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Create a repost (retweet)
    
    - **post_id**: ID of post to repost
    - **comment**: Optional comment for quote tweet
    """
    try:
        repost = PostService.create_repost(
            db=db,
            user_id=str(current_user.id),
            post_id=repost_data.post_id,
            comment=repost_data.comment
        )
    except ValueError as e:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=str(e)
        )
    
    # Get author info
    from app.models import Profile
    profile = db.query(Profile).filter(Profile.user_id == current_user.id).first()
    
    return _post_to_response(repost, current_user, profile, str(current_user.id), db)


@router.post("/{post_id}/like", status_code=status.HTTP_200_OK)
async def like_post(
    post_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Like a post
    
    - **post_id**: ID of the post to like
    
    Returns success message. Idempotent - returns success even if already liked.
    """
    # Check if post exists
    post = PostService.get_post_by_id(db, post_id)
    if not post or post.is_deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    LikeService.like_post(db, str(current_user.id), post_id)
    
    return {"message": "Post liked successfully", "post_id": post_id}


@router.delete("/{post_id}/unlike", status_code=status.HTTP_200_OK)
async def unlike_post(
    post_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Unlike a post
    
    - **post_id**: ID of the post to unlike
    
    Returns success message. Idempotent - returns success even if not liked.
    """
    # Check if post exists
    post = PostService.get_post_by_id(db, post_id)
    if not post or post.is_deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    LikeService.unlike_post(db, str(current_user.id), post_id)
    
    return {"message": "Post unliked successfully", "post_id": post_id}


@router.post("/{post_id}/reply", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
async def create_reply(
    post_id: str,
    reply_data: ReplyCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Create a reply to a post
    
    - **post_id**: ID of the post to reply to
    - **content**: Reply content (1-280 characters)
    - **media_urls**: Optional list of media URLs (max 4)
    """
    # Validate parent post exists and is not deleted
    parent_post = PostService.get_post_by_id(db, post_id)
    if not parent_post or parent_post.is_deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Validate: cannot reply to a reply (only 1 level deep)
    if parent_post.reply_to_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot reply to a reply. Reply to the original post instead."
        )
    
    # Create reply post
    reply = PostService.create_post(
        db=db,
        user_id=str(current_user.id),
        content=reply_data.content,
        media_urls=reply_data.media_urls,
        reply_to_id=post_id
    )
    
    # Get author info
    from app.models import Profile
    profile = db.query(Profile).filter(Profile.user_id == current_user.id).first()
    
    return _post_to_response(reply, current_user, profile, str(current_user.id), db)


@router.get("/{post_id}/replies", response_model=PostListResponse)
async def get_post_replies(
    post_id: str,
    page: int = Query(1, ge=1, description="Page number"),
    page_size: int = Query(20, ge=1, le=100, description="Results per page"),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Get replies to a specific post
    
    - **post_id**: ID of the post to get replies for
    - **page**: Page number (starts at 1)
    - **page_size**: Results per page (max 100)
    """
    # Validate post exists
    post = PostService.get_post_by_id(db, post_id)
    if not post or post.is_deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Get replies with pagination
    results, total = PostService.get_post_replies(
        db=db,
        post_id=post_id,
        page=page,
        page_size=page_size
    )
    
    # Convert to response format
    from app.models import Profile
    posts = []
    for post, user, profile in results:
        posts.append(_post_to_response(post, user, profile, str(current_user.id), db))
    
    has_more = (page * page_size) < total
    
    return PostListResponse(
        posts=posts,
        total=total,
        page=page,
        page_size=page_size,
        has_more=has_more
    )


@router.post("/{post_id}/repost", response_model=PostResponse, status_code=status.HTTP_201_CREATED)
async def repost(
    post_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Repost (retweet) a post
    
    Creates a new post that references the original post via repost_of_id.
    Increments the reposts_count of the original post.
    
    Validations:
    - Original post must exist and not be deleted
    - User cannot repost their own post
    - User cannot repost the same post twice
    """
    # Get original post
    original_post = PostService.get_post_by_id(db, post_id)
    if not original_post or original_post.is_deleted:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Check if user is trying to repost their own post (check BEFORE resolving chain)
    if str(original_post.user_id) == str(current_user.id):
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Cannot repost your own post"
        )
    
    # If the post to repost is itself a repost, get the actual original post
    # This ensures all reposts in a chain point to the same original
    target_post_id = post_id
    target_post = original_post
    if original_post.repost_of_id:
        # This is a repost of a repost - use the original post instead
        target_post_id = str(original_post.repost_of_id)
        actual_original = PostService.get_post_by_id(db, target_post_id)
        if actual_original and not actual_original.is_deleted:
            target_post = actual_original
            target_post_id = str(actual_original.id)
    
    # Check if user has already reposted this specific original post
    existing_repost = db.query(Post).filter(
        Post.user_id == current_user.id,
        Post.repost_of_id == target_post.id,
        Post.is_deleted == False
    ).first()
    
    if existing_repost:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="You have already reposted this post"
        )
    
    # Create repost (new post with repost_of_id)
    repost = PostService.create_repost(
        db=db,
        user_id=str(current_user.id),
        original_post_id=target_post_id
    )
    
    # Get author info
    from app.models import Profile
    profile = db.query(Profile).filter(Profile.user_id == current_user.id).first()
    
    return _post_to_response(repost, current_user, profile, str(current_user.id), db)


@router.delete("/{post_id}/repost", status_code=status.HTTP_204_NO_CONTENT)
async def delete_repost(
    post_id: str,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db)
):
    """
    Delete a repost (undo retweet)
    
    Finds the user's repost of the specified post and deletes it.
    Decrements the reposts_count of the original post.
    """
    # Get original post
    original_post = PostService.get_post_by_id(db, post_id)
    if not original_post:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Post not found"
        )
    
    # Find user's repost
    repost = db.query(Post).filter(
        Post.user_id == current_user.id,
        Post.repost_of_id == original_post.id,
        Post.is_deleted == False
    ).first()
    
    if not repost:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Repost not found"
        )
    
    # Delete repost
    PostService.delete_repost(db, str(repost.id), post_id)
    
    return None
