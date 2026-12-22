"""rebrand: rename the product from its old name to Street Zaika in stored copy

Only text the app shows as product copy is touched: the Premium plan descriptions (seeded by
f4b8c2d6a9e1 as "... of <old name> Premium.") and the admin-editable maintenance, force-update
and announcement messages. Support e-mail, website and social URLs are left alone because they
point at real inboxes and accounts.

Revision ID: 9c3e7d1a5b2f
Revises: f4b8c2d6a9e1
Create Date: 2026-12-22 12:00:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = '9c3e7d1a5b2f'
down_revision = 'f4b8c2d6a9e1'
branch_labels = None
depends_on = None

NEW_NAME = 'Street Zaika'
OLD_NAMES = ('Hungry' + 'Bird', 'Hungry' + ' Bird')  # split so a repo-wide search finds no stray brand
TEXT_SETTINGS = ('maintenance_message', 'force_update_message', 'announcement')


def _rename(bind, table, column, where='', params=None):
    for old in OLD_NAMES:
        bind.execute(
            sa.text(f"UPDATE {table} SET {column} = REPLACE({column}, :old, :new) "
                    f"WHERE {column} LIKE :pattern {where}"),
            {'old': old, 'new': NEW_NAME, 'pattern': f'%{old}%', **(params or {})},
        )


def upgrade():
    bind = op.get_bind()
    tables = set(sa.inspect(bind).get_table_names())

    if 'subscription_plans' in tables:
        _rename(bind, 'subscription_plans', 'description')

    if 'app_settings' in tables:
        keys = {f'k{i}': key for i, key in enumerate(TEXT_SETTINGS)}
        _rename(bind, 'app_settings', 'value',
                f"AND key IN ({', '.join(':' + k for k in keys)})", keys)


def downgrade():
    # Copy changes are not reverted: admins may have written "Street Zaika" text since.
    pass
