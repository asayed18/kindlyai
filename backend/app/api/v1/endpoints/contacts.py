from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from dependency_injector.wiring import Provide, inject

from app.core.container import Container
from app.services.interfaces.contact_service import IContactService
from app.services.interfaces.embedding_service import IEmbeddingService
from app.models.schemas import (
    ContactInfo, UpdateContactRequest, ContactListResponse
)

router = APIRouter()


@router.get("/", response_model=ContactListResponse)
@inject
async def list_contacts(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    search: Optional[str] = Query(None),
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """List contacts with pagination and optional search"""
    try:
        contacts = await contact_service.list_contacts(skip=skip, limit=limit, search=search)
        total_count = await contact_service.get_contacts_count(search=search)
        
        return ContactListResponse(
            contacts=contacts,
            total_count=total_count
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/{contact_id}", response_model=ContactInfo)
@inject
async def get_contact(
    contact_id: str,
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Get contact by ID"""
    try:
        contact = await contact_service.get_contact_by_id(contact_id)
        if not contact:
            raise HTTPException(status_code=404, detail="Contact not found")
        
        return contact
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/", response_model=ContactInfo)
@inject
async def create_contact(
    contact_info: ContactInfo,
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Create a new contact"""
    try:
        contact = await contact_service.create_contact(contact_info)
        return contact
        
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.put("/{contact_id}", response_model=ContactInfo)
@inject
async def update_contact(
    contact_id: str,
    update_data: UpdateContactRequest,
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Update contact information"""
    try:
        contact = await contact_service.update_contact(contact_id, update_data)
        if not contact:
            raise HTTPException(status_code=404, detail="Contact not found")
        
        return contact
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/{contact_id}")
@inject
async def delete_contact(
    contact_id: str,
    contact_service: IContactService = Depends(Provide[Container.contact_service]),
    embedding_service: IEmbeddingService = Depends(Provide[Container.embedding_service])
):
    """Delete a contact and associated face embeddings"""
    try:
        # Get embeddings associated with this contact
        embeddings = await embedding_service.get_embeddings_by_contact(contact_id)
        
        # Remove all face embeddings for this contact
        for face_id, _ in embeddings:
            await embedding_service.remove_embedding(face_id)
        
        # Delete the contact
        success = await contact_service.delete_contact(contact_id)
        if not success:
            raise HTTPException(status_code=404, detail="Contact not found")
        
        return {"message": "Contact deleted successfully"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/search/{name}", response_model=List[ContactInfo])
@inject
async def search_contacts_by_name(
    name: str,
    limit: int = Query(10, ge=1, le=50),
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Search contacts by name"""
    try:
        contacts = await contact_service.search_contacts_by_name(name, limit=limit)
        return contacts
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

