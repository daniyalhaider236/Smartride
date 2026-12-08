"""Settings loaded from environment variables and the repository-root .env file."""

from functools import lru_cache
from pathlib import Path
from typing import Literal

from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict

REPO_ROOT = Path(__file__).resolve().parents[4]


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=REPO_ROOT / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_env: Literal["development", "test", "production"] = "development"
    app_version: str = "0.1.0"

    database_url: SecretStr = Field(..., description="postgresql+asyncpg://user:pass@host:port/db")
    redis_url: str | None = None

    jwt_secret: SecretStr | None = None
    jwt_access_ttl_seconds: int = 15 * 60
    jwt_refresh_ttl_seconds: int = 30 * 24 * 60 * 60

    firebase_service_account_json: str | None = None
    map_style_url: str | None = None

    # Task-3.5: base of the public live-tracking link sent in SOS messages, and the server-side SMS provider for
    # SOS texts to emergency contacts (none chosen yet: SMS rows wait in the outbox and expire after an hour).
    public_base_url: str = "http://localhost:8000"
    sms_provider: str | None = None

    timezone: str = "Asia/Karachi"

    # Task-2.2: private document storage (local disk in development; S3/R2 needs an account) and whether only
    # approved drivers enter matching (default: yes outside development, so demo data keeps working locally).
    storage_dir: str = str(Path(__file__).resolve().parents[2] / "var" / "storage")
    require_verified_drivers: bool | None = None

    # Task-2.6: the fuel index behind the Market-Fair baseline (FR09-01). A configurable estimate, not a sourced
    # price [TBD - source needed]; set FUEL_PRICE_PKR_PER_LITRE to the current pump price.
    fuel_price_pkr_per_litre: float = 270.0

    @property
    def verified_drivers_only(self) -> bool:
        return (not self.is_development) if self.require_verified_drivers is None else self.require_verified_drivers

    @property
    def is_development(self) -> bool:
        return self.app_env == "development"


@lru_cache
def get_settings() -> Settings:
    return Settings()  # type: ignore[call-arg]
