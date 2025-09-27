from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from typing import List
import time
import numpy as np
from dependency_injector.wiring import Provide, inject

from app.core.container import Container
from app.core.config import settings
from app.services.interfaces.face_service import IFaceService
from app.services.interfaces.embedding_service import IEmbeddingService
from app.services.interfaces.contact_service import IContactService
from app.models.schemas import (
    ProcessImageRequest, ProcessImageResponse, FaceRecognitionResult,
    RegisterFaceRequest, RegisterFaceResponse, ContactInfo, UpdateContactRequest
)

router = APIRouter()


@router.post("/detect", response_model=ProcessImageResponse)
@inject
async def detect_faces(
    request: ProcessImageRequest,
    face_service: IFaceService = Depends(Provide[Container.face_service])
):
    """Detect faces in an image"""
    try:
        start_time = time.time()
        
        # Preprocess image
        image = await face_service.preprocess_image(request.image_data)
        
        # Detect faces
        detections = await face_service.detect_faces(image)
        
        # Convert to response format
        faces = []
        for detection in detections:
            face_result = FaceRecognitionResult(
                detection=detection,
                contact=None,
                match_confidence=0.0
            )
            faces.append(face_result)
        
        processing_time = time.time() - start_time
        
        return ProcessImageResponse(
            faces=faces,
            processing_time=processing_time
        )
        
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post("/recognize", response_model=ProcessImageResponse)
@inject
async def recognize_faces(
    request: ProcessImageRequest,
    face_service: IFaceService = Depends(Provide[Container.face_service]),
    embedding_service: IEmbeddingService = Depends(Provide[Container.embedding_service]),
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Recognize faces in an image and match with contacts"""
    try:
        start_time = time.time()
        
        # Preprocess image
        image = await face_service.preprocess_image(request.image_data)
        
        # Detect faces
        detections = await face_service.detect_faces(image)
        
        # Recognize each face
        faces = []
        for detection in detections:
            contact = None
            match_confidence = 0.0
            
            if detection.embedding:
                # Convert embedding to numpy array
                embedding = np.array(detection.embedding)
                
                # Search for similar embeddings
                similar_embeddings = await embedding_service.search_similar_embeddings(
                    embedding, top_k=1, threshold=settings.FACE_RECOGNITION_TOLERANCE
                )
                
                if similar_embeddings:
                    contact_id, face_id, similarity = similar_embeddings[0]
                    match_confidence = similarity
                    
                    # Get contact information
                    contact = await contact_service.get_contact_by_id(contact_id)
            
            face_result = FaceRecognitionResult(
                detection=detection,
                contact=contact,
                match_confidence=match_confidence
            )
            faces.append(face_result)
        
        processing_time = time.time() - start_time
        
        return ProcessImageResponse(
            faces=faces,
            processing_time=processing_time
        )
        
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post("/register", response_model=RegisterFaceResponse)
@inject
async def register_face(
    request: RegisterFaceRequest,
    face_service: IFaceService = Depends(Provide[Container.face_service]),
    embedding_service: IEmbeddingService = Depends(Provide[Container.embedding_service]),
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Register a new face with contact information"""
    try:
        # Preprocess image
        image = await face_service.preprocess_image(request.image_data)
        
        # Extract face embedding
        face_location = request.face_bounding_box
        embedding = await face_service.extract_face_embedding(image, face_location)
        
        if embedding is None:
            return RegisterFaceResponse(
                success=False,
                contact_id="",
                face_id="",
                message="No face found in the provided image"
            )
        
        # Get or create contact
        contact = await contact_service.get_contact_by_id(request.contact_info.contact_id)
        if contact is None:
            # Contact doesn't exist, create a new one
            contact = await contact_service.create_contact(request.contact_info)
        else:
            # Contact exists, update it with new information if provided
            if request.contact_info.name != contact.name or \
               request.contact_info.relationship != contact.relationship or \
               request.contact_info.phone != contact.phone or \
               request.contact_info.email != contact.email or \
               request.contact_info.notes != contact.notes:
                # Update existing contact with new info
                update_request = UpdateContactRequest(
                    name=request.contact_info.name,
                    relationship=request.contact_info.relationship,
                    phone=request.contact_info.phone,
                    email=request.contact_info.email,
                    notes=request.contact_info.notes,
                )
                contact = await contact_service.update_contact(
                    contact.contact_id,
                    update_request
                )
        
        # Generate face ID
        face_id = f"face_{contact.contact_id}_{int(time.time())}"
        
        # Store embedding
        success = await embedding_service.add_embedding(
            embedding, contact.contact_id, face_id
        )
        
        if success:
            return RegisterFaceResponse(
                success=True,
                contact_id=contact.contact_id,
                face_id=face_id,
                message="Face registered successfully"
            )
        else:
            # Clean up contact if embedding storage failed
            await contact_service.delete_contact(contact.contact_id)
            return RegisterFaceResponse(
                success=False,
                contact_id="",
                face_id="",
                message="Failed to store face embedding"
            )
            
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.post("/upload", response_model=ProcessImageResponse)
@inject
async def upload_and_recognize(
    file: UploadFile = File(...),
    face_service: IFaceService = Depends(Provide[Container.face_service]),
    embedding_service: IEmbeddingService = Depends(Provide[Container.embedding_service]),
    contact_service: IContactService = Depends(Provide[Container.contact_service])
):
    """Upload an image file and recognize faces"""
    try:
        start_time = time.time()
        
        # Read file content
        file_content = await file.read()
        
        # Preprocess image
        image = await face_service.preprocess_image(file_content)
        
        # Detect faces
        detections = await face_service.detect_faces(image)
        
        # Recognize each face
        faces = []
        for detection in detections:
            contact = None
            match_confidence = 0.0
            
            if detection.embedding:
                embedding = np.array(detection.embedding)
                
                similar_embeddings = await embedding_service.search_similar_embeddings(
                    embedding, top_k=1, threshold=settings.FACE_RECOGNITION_TOLERANCE
                )
                
                if similar_embeddings:
                    contact_id, face_id, similarity = similar_embeddings[0]
                    match_confidence = similarity
                    contact = await contact_service.get_contact_by_id(contact_id)
            
            face_result = FaceRecognitionResult(
                detection=detection,
                contact=contact,
                match_confidence=match_confidence
            )
            faces.append(face_result)
        
        processing_time = time.time() - start_time
        
        return ProcessImageResponse(
            faces=faces,
            processing_time=processing_time
        )
        
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))

