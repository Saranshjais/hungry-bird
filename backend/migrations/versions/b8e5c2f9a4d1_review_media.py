"""review photos and videos: review_media table

Revision ID: b8e5c2f9a4d1
Revises: a1d4f7b3c8e2
Create Date: 2026-12-22 22:10:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'b8e5c2f9a4d1'
down_revision = 'a1d4f7b3c8e2'
branch_labels = None
depends_on = None


def upgrade():
    # No ON DELETE CASCADE on purpose: the app must see every deleted row to remove its Cloudinary file.
    op.create_table(
        'review_media',
        sa.Column('id', sa.Integer(), nullable=False),
        sa.Column('rating_id', sa.Integer(), nullable=False),
        sa.Column('type', sa.String(length=10), nullable=False),
        sa.Column('status', sa.String(length=20), nullable=False),
        sa.Column('public_id', sa.String(length=200), nullable=False),
        sa.Column('source_public_id', sa.String(length=200), nullable=True),
        sa.Column('url', sa.String(length=500), nullable=True),
        sa.Column('thumb_url', sa.String(length=500), nullable=True),
        sa.Column('width', sa.Integer(), nullable=True),
        sa.Column('height', sa.Integer(), nullable=True),
        sa.Column('duration', sa.Float(), nullable=True),
        sa.Column('created_at', sa.DateTime(), nullable=False),
        sa.Column('checked_at', sa.DateTime(), nullable=True),
        sa.Column('lease_until', sa.DateTime(), nullable=True),
        sa.ForeignKeyConstraint(['rating_id'], ['ratings.id']),
        sa.PrimaryKeyConstraint('id'),
    )
    with op.batch_alter_table('review_media') as batch_op:
        batch_op.create_index('ix_review_media_rating_id', ['rating_id'])
        batch_op.create_index('ix_review_media_source_public_id', ['source_public_id'])


def downgrade():
    with op.batch_alter_table('review_media') as batch_op:
        batch_op.drop_index('ix_review_media_source_public_id')
        batch_op.drop_index('ix_review_media_rating_id')
    op.drop_table('review_media')
