from fastapi import APIRouter

from app.api.v1.endpoints import faces, contacts

api_router = APIRouter()

api_router.include_router(faces.router, prefix="/faces", tags=["faces"])
api_router.include_router(contacts.router, prefix="/contacts", tags=["contacts"])

