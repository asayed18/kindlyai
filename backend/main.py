from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import os

from app.core.config import settings
from app.core.container import container
from app.api.v1.api import api_router
from app.models.schemas import HealthCheck

# Create FastAPI application
app = FastAPI(
    title=settings.PROJECT_NAME,
    description=settings.DESCRIPTION,
    version=settings.VERSION,
    openapi_url=f"{settings.API_V1_STR}/openapi.json"
)

# Set up CORS
if settings.BACKEND_CORS_ORIGINS:
    app.add_middleware(
        CORSMiddleware,
        allow_origins=[str(origin) for origin in settings.BACKEND_CORS_ORIGINS],
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

# Configure dependency injection
container.wire(modules=[
    "app.api.v1.endpoints.faces",
    "app.api.v1.endpoints.contacts"
])

# Include API router
app.include_router(api_router, prefix=settings.API_V1_STR)

# Create necessary directories
@app.on_event("startup")
async def startup_event():
    """Create necessary directories on startup"""
    directories = [
        settings.UPLOADS_DIR,
        settings.EMBEDDINGS_DIR,
        os.path.dirname(settings.CONTACTS_DB_PATH),
        os.path.dirname(settings.FAISS_INDEX_PATH)
    ]
    
    for directory in directories:
        if directory:
            os.makedirs(directory, exist_ok=True)
    
    print(f"✅ {settings.PROJECT_NAME} started successfully!")
    print(f"📊 API Documentation available at: /docs")
    print(f"🔍 Alternative docs at: /redoc")

@app.get("/health", response_model=HealthCheck)
async def health_check():
    """Health check endpoint"""
    return HealthCheck(
        status="healthy",
        version=settings.VERSION
    )

@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": f"Welcome to {settings.PROJECT_NAME}",
        "version": settings.VERSION,
        "docs": "/docs",
        "health": "/health"
    }

# Global exception handler
@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    """Global exception handler for unhandled exceptions"""
    return JSONResponse(
        status_code=500,
        content={
            "message": "Internal server error",
            "detail": str(exc)
        }
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )

