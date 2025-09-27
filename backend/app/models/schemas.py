from pydantic import BaseModel, Field, validator
from typing import Optional, List, Tuple
from datetime import datetime
import uuid


class FaceDetection(BaseModel):
    """Face detection result model"""
    face_id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    bounding_box: Tuple[int, int, int, int]  # (top, right, bottom, left)
    confidence: float = Field(ge=0.0, le=1.0)
    embedding: Optional[List[float]] = None


class ContactInfo(BaseModel):
    """Contact information model"""
    contact_id: str = Field(default_factory=lambda: str(uuid.uuid4()))
    name: str = Field(..., min_length=1, max_length=100)
    relationship: Optional[str] = Field(None, max_length=100)
    phone: Optional[str] = Field(None, max_length=20)
    email: Optional[str] = Field(None, max_length=100)
    notes: Optional[str] = Field(None, max_length=500)
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    @validator('contact_id', pre=True, always=True)
    def ensure_contact_id(cls, v):
        """Ensure contact_id is never empty"""
        if not v or (isinstance(v, str) and v.strip() == ''):
            return str(uuid.uuid4())
        return v


class FaceRecognitionResult(BaseModel):
    """Face recognition result with contact info"""
    detection: FaceDetection
    contact: Optional[ContactInfo] = None
    match_confidence: float = Field(ge=0.0, le=1.0, default=0.0)


class ProcessImageRequest(BaseModel):
    """Request model for image processing"""
    image_data: str = Field(..., description="Base64 encoded image data")
    detect_only: bool = Field(default=False, description="Only detect faces, don't recognize")


class ProcessImageResponse(BaseModel):
    """Response model for image processing"""
    faces: List[FaceRecognitionResult]
    processing_time: float


class RegisterFaceRequest(BaseModel):
    """Request model for registering a new face"""
    image_data: str = Field(..., description="Base64 encoded image data")
    contact_info: ContactInfo
    face_bounding_box: Optional[Tuple[int, int, int, int]] = None


class RegisterFaceResponse(BaseModel):
    """Response model for face registration"""
    success: bool
    contact_id: str
    face_id: str
    message: str


class UpdateContactRequest(BaseModel):
    """Request model for updating contact info"""
    name: Optional[str] = Field(None, min_length=1, max_length=100)
    relationship: Optional[str] = Field(None, max_length=100)
    phone: Optional[str] = Field(None, max_length=20)
    email: Optional[str] = Field(None, max_length=100)
    notes: Optional[str] = Field(None, max_length=500)


class ContactListResponse(BaseModel):
    """Response model for contact list"""
    contacts: List[ContactInfo]
    total_count: int


class HealthCheck(BaseModel):
    """Health check response"""
    status: str
    version: str
    timestamp: datetime = Field(default_factory=datetime.utcnow)

