from sqlalchemy import String, text
from sqlalchemy.orm import Mapped, mapped_column

from .base import Base
from .mixins import IntIdMixin, CreatedAtMixin


class User(IntIdMixin, CreatedAtMixin, Base):
    name: Mapped[str | None] = mapped_column(String(40), nullable=True)
    surname: Mapped[str | None] = mapped_column(String(256), nullable=True)
    nickname: Mapped[str] = mapped_column(unique=True)
    phone_number: Mapped[str | None] = mapped_column(String(20), unique=True, nullable=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    email: Mapped[str] = mapped_column(String(255), unique=True)
    timezone: Mapped[str] = mapped_column(
        String(32),
        default='Etc/UTC',
        server_default=text("'Etc/UTC'"),
    )
