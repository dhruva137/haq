from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    google_api_key: str
    firebase_project_id: str
    database_url: str = "firestore"
    environment: str = "development"

    class Config:
        env_file = ".env"

settings = Settings()
