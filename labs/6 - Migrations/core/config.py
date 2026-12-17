from pydantic import BaseModel, Field, PostgresDsn, model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

class RunConfig(BaseModel):
    host: str = '0.0.0.0'
    port: int = 8000

class ApiPrefix(BaseModel):
    prefix: str = '/api'
    users: str = '/users'
    tasks: str = '/tasks'
    habits: str = '/habits'
    workspaces: str = '/workspaces'
    olap: str = '/olap'

class DatabaseConfig(BaseModel):
    url: PostgresDsn
    echo: bool = False
    echo_pool: bool = False

    # https://alembic.sqlalchemy.org/en/latest/naming.html
    naming_convention: dict[str, str] = {
        "ix": "ix_%(column_0_label)s",
        "uq": "uq_%(table_name)s_%(column_0_name)s",
        "ck": "ck_%(table_name)s_%(constraint_name)s",
        "fk": "fk_%(table_name)s_%(column_0_name)s_%(referred_table_name)s",
        "pk": "pk_%(table_name)s"
    }

class APIConfig(BaseModel):
    page_size: int = Field(default=20, ge=1)

# https://pydantic.dev/docs/validation/latest/concepts/pydantic_settings/
class Setting(BaseSettings):
    model_config = SettingsConfigDict(
        env_file='.env',
        case_sensitive=False, 
        env_nested_delimiter='__',
        env_prefix='APP_CONFIG__',
        extra='ignore'
    )
    run: RunConfig = RunConfig()
    api: ApiPrefix = ApiPrefix()
    pagination: APIConfig = APIConfig()
    db: DatabaseConfig

settings = Setting()