from __future__ import annotations

from datetime import date, datetime
from typing import TYPE_CHECKING

from sqlalchemy import (
    BigInteger,
    CheckConstraint,
    Date,
    ForeignKey,
    SMALLINT,
    TEXT,
    VARCHAR,
    func,
    text,
)
from sqlalchemy.dialects.postgresql import ARRAY
from sqlalchemy.orm import Mapped, mapped_column, relationship

from utils import utc_now
from .base import Base
from .mixins import IntIdMixin, CreatedAtMixin, UpdatedAtMixin, DeletedAtMixin

if TYPE_CHECKING:
    from .users import User


class Habits(Base, IntIdMixin, CreatedAtMixin, DeletedAtMixin, UpdatedAtMixin):
    __table_args__ = (
        CheckConstraint(
            "array_ndims(frequency_days) = 1 "
            "AND cardinality(frequency_days) BETWEEN 1 AND 7",
            name="habits_frequency_days_check",
        ),
        CheckConstraint(
            "status IN ('ACTIVE', 'PAUSED', 'ARCHIVED', 'DRAFT', 'DROPPED', 'FAILED')",
            name="habits_status_check",
        ),
    )

    name: Mapped[str] = mapped_column(VARCHAR(256), nullable=False)
    description: Mapped[str | None] = mapped_column(TEXT, nullable=True)

    creator_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    category_id: Mapped[int | None] = mapped_column(
        BigInteger, ForeignKey("habits_categories.id", ondelete="SET NULL"), nullable=True
    )

    timezone: Mapped[str] = mapped_column(
        VARCHAR(32), default="Etc/UTC", server_default=text("'Etc/UTC'"), nullable=False
    )
    frequency_days: Mapped[list[int]] = mapped_column(
        ARRAY(SMALLINT),
        default=lambda: [1, 2, 3, 4, 5, 6, 7],
        server_default=text("'{1, 2, 3, 4, 5, 6, 7}'"),
        nullable=False,
    )
    status: Mapped[str] = mapped_column(
        VARCHAR(16), default="ACTIVE", server_default=text("'ACTIVE'"), nullable=False
    )
    start_day: Mapped[date | None] = mapped_column(Date, nullable=True)
    end_day: Mapped[date | None] = mapped_column(Date, nullable=True)

    creator: Mapped["User"] = relationship("User")
    category: Mapped["HabitsCategories | None"] = relationship(
        "HabitsCategories", back_populates="habits", foreign_keys=[category_id]
    )
    completions: Mapped[list["HabitCompletions"]] = relationship(
        "HabitCompletions",
        back_populates="habit",
        cascade="all, delete-orphan",
        passive_deletes=True,
    )


class HabitCompletions(Base, IntIdMixin):
    __tablename__ = "habit_completions"
    __table_args__ = (
        CheckConstraint(
            "status IN ('COMPLETED', 'SKIPPED', 'MISSED', 'PARTIALLY_COMPLETED')",
            name="habit_completions_status_check",
        ),
    )

    habit_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey("habits.id", ondelete="CASCADE"), nullable=False
    )
    local_timestamp: Mapped[date] = mapped_column(Date, nullable=False)
    completed_at: Mapped[datetime | None] = mapped_column(
        default=utc_now, server_default=func.now(), nullable=True
    )
    actual_value: Mapped[int | None] = mapped_column(SMALLINT, nullable=True)
    note: Mapped[str | None] = mapped_column(TEXT, nullable=True)
    status: Mapped[str] = mapped_column(
        VARCHAR(256), default="COMPLETED", server_default=text("'COMPLETED'"), nullable=False
    )

    habit: Mapped["Habits"] = relationship("Habits", back_populates="completions")


class HabitsCategories(Base, IntIdMixin, CreatedAtMixin, DeletedAtMixin, UpdatedAtMixin):
    __tablename__ = "habits_categories"

    user_id: Mapped[int] = mapped_column(
        BigInteger, ForeignKey("users.id", ondelete="CASCADE"), nullable=False
    )
    name: Mapped[str] = mapped_column(VARCHAR(256), nullable=False)
    color: Mapped[str] = mapped_column(
        VARCHAR(8), default="#fff9e2", server_default=text("'#fff9e2'"), nullable=False
    )

    user: Mapped["User"] = relationship("User")
    habits: Mapped[list["Habits"]] = relationship("Habits", back_populates="category")
