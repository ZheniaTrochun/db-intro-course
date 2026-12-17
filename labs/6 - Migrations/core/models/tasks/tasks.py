from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING, Literal

from sqlalchemy import (
    BigInteger,
    CheckConstraint,
    ForeignKey,
    SMALLINT,
    String,
    TEXT,
    text,
)
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..base import Base
from ..mixins import IntIdMixin, CreatedAtMixin, UpdatedAtMixin, DeletedAtMixin

if TYPE_CHECKING:
    from ..users import User
    from ..workspace import Workspace
    from .task_categories import TaskCategory


TaskStatus = Literal['OPEN', 'IN_PROGRESS', 'DONE', 'CLOSED', 'CANCELLED']


class Task(IntIdMixin, CreatedAtMixin, UpdatedAtMixin, DeletedAtMixin, Base):
    __table_args__ = (
        CheckConstraint(
            "status IN ('OPEN', 'IN_PROGRESS', 'DONE', 'CLOSED', 'CANCELLED')",
            name='chk_task_status',
        ),
        CheckConstraint('priority > 0', name='chk_task_priority'),
        CheckConstraint(
            'deadline IS NULL OR deadline >= created_at',
            name='chk_task_deadline',
        ),
    )

    creator_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey('users.id', ondelete='CASCADE'), nullable=False
    )
    assignee_id: Mapped[int | None] = mapped_column(
        BigInteger, ForeignKey('users.id', ondelete='SET NULL'), nullable=True
    )
    workspace_id: Mapped[int | None] = mapped_column(
        BigInteger, ForeignKey('workspaces.id', ondelete='CASCADE'), nullable=True
    )
    category_id: Mapped[int | None] = mapped_column(
        BigInteger, ForeignKey('task_categories.id', ondelete='SET NULL'), nullable=True
    )

    name: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[str | None] = mapped_column(TEXT, nullable=True)
    timezone: Mapped[str] = mapped_column(
        String(32), default='Etc/UTC', server_default=text("'Etc/UTC'"), nullable=False
    )
    status: Mapped[TaskStatus] = mapped_column(
        String(30), default='OPEN', server_default=text("'OPEN'"), nullable=False
    )
    priority: Mapped[int | None] = mapped_column(SMALLINT, nullable=True)
    deadline: Mapped[datetime | None] = mapped_column(nullable=True)

    creator: Mapped['User'] = relationship('User', foreign_keys=[creator_id])
    assignee: Mapped['User | None'] = relationship('User', foreign_keys=[assignee_id])
    workspace: Mapped['Workspace | None'] = relationship(
        'Workspace', back_populates='tasks', foreign_keys=[workspace_id]
    )
    category: Mapped['TaskCategory | None'] = relationship(
        'TaskCategory', back_populates='tasks', foreign_keys=[category_id]
    )
