from pydantic import BaseModel, Field
from typing import List
import os


class Settings(BaseModel):
    """Application settings"""
    
    # API Configuration
    API_V1_STR: str = Field(default_factory=lambda: os.getenv("API_V1_STR", "/api/v1"))
    PROJECT_NAME: str = Field(default_factory=lambda: os.getenv("PROJECT_NAME", "Meminto Memory Assistant"))
    VERSION: str = Field(default_factory=lambda: os.getenv("VERSION", "1.0.0"))
    DESCRIPTION: str = Field(default_factory=lambda: os.getenv("DESCRIPTION", "Face recognition and memory assistance API"))
    
    # CORS - Allow all origins for local development (Flutter uses dynamic ports)
    BACKEND_CORS_ORIGINS: List[str] = Field(default_factory=lambda: ["*"])
    
    # Face Recognition Settings
    FACE_RECOGNITION_MODEL: str = Field(default_factory=lambda: os.getenv("FACE_RECOGNITION_MODEL", "hog"))
    FACE_RECOGNITION_TOLERANCE: float = Field(default_factory=lambda: float(os.getenv("FACE_RECOGNITION_TOLERANCE", "0.85")))
    
    # Storage paths
    UPLOADS_DIR: str = Field(default_factory=lambda: os.getenv("UPLOADS_DIR", "uploads"))
    EMBEDDINGS_DIR: str = Field(default_factory=lambda: os.getenv("EMBEDDINGS_DIR", "embeddings"))
    CONTACTS_DB_PATH: str = Field(default_factory=lambda: os.getenv("CONTACTS_DB_PATH", "data/contacts.db"))
    
    # FAISS Settings
    FAISS_INDEX_PATH: str = Field(default_factory=lambda: os.getenv("FAISS_INDEX_PATH", "data/face_embeddings.index"))
    EMBEDDING_DIMENSION: int = Field(default_factory=lambda: int(os.getenv("EMBEDDING_DIMENSION", "128")))


settings = Settings()

