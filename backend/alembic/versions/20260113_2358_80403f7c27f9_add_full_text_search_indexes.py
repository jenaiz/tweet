"""add_full_text_search_indexes

Revision ID: 80403f7c27f9
Revises: 7c968b36f766
Create Date: 2026-01-13 23:58:35.565358

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = '80403f7c27f9'
down_revision: Union[str, None] = '7c968b36f766'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    # Add GIN index on posts.content for full-text search
    op.execute("""
        CREATE INDEX idx_posts_content_gin 
        ON posts 
        USING gin(to_tsvector('english', content))
    """)
    
    # Add GIN index on users.username for pattern matching
    op.execute("""
        CREATE INDEX idx_users_username_gin 
        ON users 
        USING gin(username gin_trgm_ops)
    """)
    
    # Add GIN index on profiles.display_name for pattern matching
    op.execute("""
        CREATE INDEX idx_profiles_display_name_gin 
        ON profiles 
        USING gin(display_name gin_trgm_ops)
    """)
    
    # Add index on hashtags.tag for efficient lookups (already exists, skip)
    # op.create_index('idx_hashtags_tag', 'hashtags', ['tag'], unique=False)
    
    # Add index on hashtags.usage_count for trending queries
    op.create_index('idx_hashtags_usage_count', 'hashtags', ['usage_count'], unique=False)


def downgrade() -> None:
    op.drop_index('idx_hashtags_usage_count', table_name='hashtags')
    # op.drop_index('idx_hashtags_tag', table_name='hashtags')  # already exists
    op.execute('DROP INDEX IF EXISTS idx_profiles_display_name_gin')
    op.execute('DROP INDEX IF EXISTS idx_users_username_gin')
    op.execute('DROP INDEX IF EXISTS idx_posts_content_gin')
