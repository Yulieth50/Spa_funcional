from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    database_url: str = "postgresql+psycopg://spa:spa@localhost:5432/spa_funcional"
    cors_origins: str = "http://localhost:5173"
    api_prefix: str = "/api/v1"
    jwt_secret: str = "development-only-change-before-deploy"
    jwt_expire_minutes: int = 60 * 12

    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")

    @property
    def allowed_origins(self) -> list[str]:
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


settings = Settings()
