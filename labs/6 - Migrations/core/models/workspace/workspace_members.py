from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING, Literal

from sqlalchemy import BigInteger, CheckConstraint, ForeignKey, String, func, text
from sqlalchemy.orm import Mapped, mapped_column, relationship

from utils import utc_now
from ..base import Base

if TYPE_CHECKING:
    from ..users import User
    from .workspaces import Workspace


WorkspaceMembersStatus = Literal["ACTIVE", "INVITED", "DEACTIVATED", "ARCHIVED"]
WorkspaceRole = Literal["ADMIN", "OWNER", "MEMBER", "GUEST"]


class WorkspaceMembers(Base):
    __table_args__ = (
        CheckConstraint(
            "status IN ('ACTIVE', 'INVITED', 'DEACTIVATED', 'ARCHIVED')",
            name="chk_workspace_members_role",
        ),
        CheckConstraint(
            "status IN ('ACTIVE', 'ARCHIVED', 'SUSPENDED')",
            name="chk_workspace_members_status",
        ),
    )

    user_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey('users.id', ondelete='CASCADE'),
        nullable=False, primary_key=True
    )
    workspace_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey('workspaces.id', ondelete='CASCADE'),
        nullable=False, primary_key=True
    )
    role: Mapped[WorkspaceRole] = mapped_column(
        String(30), default="MEMBER", server_default=text("'MEMBER'"), nullable=False
    )
    status: Mapped[WorkspaceMembersStatus] = mapped_column(
        String(30), default="ACTIVE", server_default=text("'ACTIVE'"), nullable=False
    )
    joined_at: Mapped[datetime] = mapped_column(
        default=utc_now, server_default=func.now(), nullable=False, onupdate=utc_now
    )

    user: Mapped['User'] = relationship('User', foreign_keys=[user_id])
    workspace: Mapped['Workspace'] = relationship('Workspace', foreign_keys=[workspace_id])
