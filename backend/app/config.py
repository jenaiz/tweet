"""
Application configuration
"""
from typing import List
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Application settings"""
    
    # Database
    DATABASE_URL: str
    
    # Security
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    
    # JWT
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60
    REFRESH_TOKEN_EXPIRE_DAYS: int = 7
    
    # CORS - Will be split by comma in .env
    CORS_ORIGINS: str = "http://localhost:3000,http://localhost:8080"
    
    # Environment
    ENVIRONMENT: str = "development"
    
    # API
    API_BASE_URL: str = "http://localhost:8000"
    
    # Logging
    LOG_LEVEL: str = "INFO"
    
    # OAuth2 - Google (optional)
    GOOGLE_CLIENT_ID: str | None = None
    GOOGLE_CLIENT_SECRET: str | None = None
    
    # OAuth2 - Apple (optional)
    APPLE_CLIENT_ID: str | None = None
    APPLE_TEAM_ID: str | None = None
    APPLE_KEY_ID: str | None = None
    APPLE_PRIVATE_KEY_PATH: str | None = None
    
    # OAuth2 - Facebook (example of extensibility)
    FACEBOOK_APP_ID: str | None = None
    FACEBOOK_APP_SECRET: str | None = None
    
    model_config = SettingsConfigDict(
        env_file=".env",
        case_sensitive=True
    )
    
    def get_cors_origins(self) -> List[str]:
        """Get CORS origins as a list"""
        return [origin.strip() for origin in self.CORS_ORIGINS.split(',')]


# Global settings instance
settings = Settings()
