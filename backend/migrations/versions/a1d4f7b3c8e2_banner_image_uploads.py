"""banner image uploads: app_images table and app_banners.show_title

Revision ID: a1d4f7b3c8e2
Revises: 9c3e7d1a5b2f
Create Date: 2026-12-22 20:40:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'a1d4f7b3c8e2'
down_revision = '9c3e7d1a5b2f'
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        'app_images',
        sa.Column('id', sa.String(length=32), nullable=False),
        sa.Column('content_type', sa.String(length=30), nullable=False),
        sa.Column('data', sa.LargeBinary(), nullable=False),
        sa.Column('created_at', sa.DateTime(), nullable=True),
        sa.PrimaryKeyConstraint('id'),
    )
    with op.batch_alter_table('app_banners') as batch_op:
        batch_op.add_column(sa.Column('show_title', sa.Boolean(), nullable=False, server_default=sa.true()))


def downgrade():
    with op.batch_alter_table('app_banners') as batch_op:
        batch_op.drop_column('show_title')
    op.drop_table('app_images')
