from sqlalchemy import DateTime, MetaData
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column
from sqlalchemy.orm import DeclarativeBase
from sqlalchemy.orm import declared_attr
from datetime import datetime

from core.config import settings
from utils import camel_case_to_snake_case

# https://docs.sqlalchemy.org/en/21/orm/declarative_styles.html
class Base(DeclarativeBase):
    __abstract__ = True

    metadata = MetaData(
        naming_convention=settings.db.naming_convention
    )

    @declared_attr.directive
    def __tablename__(cls) -> str:
        return camel_case_to_snake_case(cls.__name__)
    
    type_annotation_map = {
        datetime: DateTime(timezone=True),
    }
