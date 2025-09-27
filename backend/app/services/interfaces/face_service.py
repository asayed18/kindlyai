from abc import ABC, abstractmethod
from typing import List, Optional, Tuple
import numpy as np
from PIL import Image

from app.models.schemas import FaceDetection


class IFaceService(ABC):
    """Interface for face detection and recognition services"""
    
    @abstractmethod
    async def detect_faces(self, image: Image.Image) -> List[FaceDetection]:
        """
        Detect faces in an image and return face detections with bounding boxes
        
        Args:
            image: PIL Image object
            
        Returns:
            List of FaceDetection objects with bounding boxes and confidence scores
        """
        pass
    
    @abstractmethod
    async def extract_face_embedding(self, image: Image.Image, face_location: Optional[Tuple[int, int, int, int]] = None) -> Optional[np.ndarray]:
        """
        Extract face embedding from an image
        
        Args:
            image: PIL Image object
            face_location: Optional face location (top, right, bottom, left)
            
        Returns:
            Face embedding as numpy array or None if no face found
        """
        pass
    
    @abstractmethod
    async def verify_faces(self, embedding1: np.ndarray, embedding2: np.ndarray, threshold: Optional[float] = None) -> Tuple[bool, float]:
        """
        Verify if two face embeddings belong to the same person
        
        Args:
            embedding1: First face embedding
            embedding2: Second face embedding
            threshold: Optional custom threshold for verification
            
        Returns:
            Tuple of (is_match: bool, confidence: float)
        """
        pass
    
    @abstractmethod
    async def preprocess_image(self, image_data: bytes) -> Image.Image:
        """
        Preprocess image data for face detection
        
        Args:
            image_data: Raw image bytes
            
        Returns:
            Preprocessed PIL Image
        """
        pass

