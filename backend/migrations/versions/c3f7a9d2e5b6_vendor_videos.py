"""vendor videos: vendors.video_url, filled for the vendors whose video was checked

Revision ID: c3f7a9d2e5b6
Revises: b8e5c2f9a4d1
Create Date: 2026-12-23 23:00:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'c3f7a9d2e5b6'
down_revision = 'b8e5c2f9a4d1'
branch_labels = None
depends_on = None

# (vendor id, vendor name, YouTube id). The name must match too: ids differ between databases.
CHECKED_VIDEOS = [
    (927, 'Karodiya', '5X4v_jy4h-E'),
    (811, 'Bharatpur Kachori', 'c5CpAg1FJLE'),
    (387, 'barfiwala sweets', '3DQvFA3ynHo'),
    (355, 'Bhatia Paneer Bhandar', 'dtFcvHgb-Ls'),
    (799, 'Krishna Lassi Wala', '3zG41eNixe4'),
    (303, 'Panna Lal Kulfi Wale', 'Xyi4UXTYXtM'),
    (878, 'Bro Momos', 'gofvA7ZqGZ4'),
    (719, 'Sanskriti Chaat', 'XBSR6px5FcM'),
    (916, 'Khuteta Namkeen Bhandar', 'ddekNXUuVGA'),
    (780, 'Lala Ji Pakodi Wale', 'U3sUbDhC_ao'),
    (840, 'Radhe Kachori Wala', 'Fhm_CCOvdX0'),
    (936, 'Shankar Samosa', 'JybEyvTkNU0'),
    (844, 'Shree Karni Bedai Kachori', 'LNmO_IyGXK4'),
    (925, 'Brijwasi Falooda Ice-Cream', 'bWSospquG-A'),
    (166, 'Kabul Chicken Sajji', 'FP6qzn-ow34'),
    (508, 'Shree Egg Roll Wala', 'E0jIJQbyq0s'),
    (457, 'Kanhaiya Bhatia Chat Bhandar', 'U6yJ-aU-4Co'),
    (818, 'Saboo Ji Pethe Wale', 'kvD3m0qv5KE'),
    (425, 'Ganga Juice Center', 'VS7FwYkfbpM'),
    (982, 'Bhanwar Lal Kailash Chand Halwai', 'OFqvLNv6xLk'),
    (466, 'Moulana Halwai Rajasthan sweet House', 'Q4RRg20KdnM'),
    (441, 'Jai Shankar Namkeen Bhandar', 'aswUxhb14_Y'),
    (994, 'Ankurit Kachhori Wala', 'xF7KgnSGBH4'),
]


def upgrade():
    with op.batch_alter_table('vendors') as batch_op:
        batch_op.add_column(sa.Column('video_url', sa.String(length=300), nullable=True))
    vendors = sa.table('vendors', sa.column('id', sa.Integer), sa.column('name', sa.String),
                       sa.column('video_url', sa.String))
    for vendor_id, name, video in CHECKED_VIDEOS:
        op.execute(vendors.update()
                   .where(vendors.c.id == vendor_id, sa.func.trim(vendors.c.name) == name)
                   .values(video_url=f'https://www.youtube.com/watch?v={video}'))


def downgrade():
    with op.batch_alter_table('vendors') as batch_op:
        batch_op.drop_column('video_url')
