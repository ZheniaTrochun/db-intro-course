from __future__ import annotations

from typing import TYPE_CHECKING, Literal

from sqlalchemy import BigInteger, CheckConstraint, ForeignKey, String, TEXT, text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from ..base import Base
from ..mixins import IntIdMixin, CreatedAtMixin, UpdatedAtMixin, DeletedAtMixin

if TYPE_CHECKING:
    from ..users import User
    from ..tasks import Task, TaskCategory


WorkspaceStatus = Literal["ACTIVE", "ARCHIVED", "SUSPENDED"]


class Workspace(IntIdMixin, CreatedAtMixin, UpdatedAtMixin, DeletedAtMixin, Base):
    __table_args__ = (
        CheckConstraint(
            "status IN ('ACTIVE', 'ARCHIVED', 'SUSPENDED')",
            name="chk_workspace_status",
        ),
    )

    owner_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey('users.id', ondelete='CASCADE'),
        # nullabe=False
    )
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    description: Mapped[str | None] = mapped_column(TEXT, nullable=True)
    status: Mapped[WorkspaceStatus] = mapped_column(
        String(30), default="ACTIVE", server_default=text("'ACTIVE'"), nullable=False
    )

    owner: Mapped['User'] = relationship('User', foreign_keys=[owner_id])
    tasks: Mapped['Task'] = relationship('Task', back_populates='workspace')
    task_categories: Mapped['TaskCategory'] = relationship(
        'TaskCategory', back_populates='workspace'
    )
