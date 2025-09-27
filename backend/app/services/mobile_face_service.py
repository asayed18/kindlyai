import face_recognition
import numpy as np
from PIL import Image
from typing import List, Optional, Tuple
import io
import base64
import cv2

from app.services.interfaces.face_service import IFaceService
from app.models.schemas import FaceDetection


class MobileFaceService(IFaceService):
    """MobileFace service implementation using face_recognition library"""
    
    def __init__(self, model_name: str = "hog", tolerance: float = 0.85):
        self.model_name = model_name
        self.tolerance = tolerance
    
    async def detect_faces(self, image: Image.Image) -> List[FaceDetection]:
        """Detect faces in an image and return face detections with bounding boxes"""
        try:
            # Convert PIL image to numpy array
            image_array = np.array(image)
            
            # Detect face locations
            face_locations = face_recognition.face_locations(image_array, model=self.model_name)
            
            detections = []
            for i, location in enumerate(face_locations):
                # face_recognition returns (top, right, bottom, left)
                top, right, bottom, left = location
                
                # Calculate confidence (simplified - face_recognition doesn't provide confidence scores)
                # We use a default high confidence for detected faces
                confidence = 0.95
                
                detection = FaceDetection(
                    bounding_box=(top, right, bottom, left),
                    confidence=confidence
                )
                
                # Extract embedding for this face
                face_encodings = face_recognition.face_encodings(
                    image_array, 
                    known_face_locations=[location]
                )
                
                if face_encodings:
                    detection.embedding = face_encodings[0].tolist()
                
                detections.append(detection)
            
            return detections
            
        except Exception as e:
            print(f"Error in face detection: {str(e)}")
            return []
    
    async def extract_face_embedding(self, image: Image.Image, face_location: Optional[Tuple[int, int, int, int]] = None) -> Optional[np.ndarray]:
        """Extract face embedding from an image"""
        try:
            image_array = np.array(image)
            
            if face_location:
                # Use provided face location
                face_encodings = face_recognition.face_encodings(
                    image_array,
                    known_face_locations=[face_location]
                )
            else:
                # Auto-detect faces
                face_encodings = face_recognition.face_encodings(image_array)
            
            if face_encodings:
                return face_encodings[0]
            return None
            
        except Exception as e:
            print(f"Error in face embedding extraction: {str(e)}")
            return None
    
    async def verify_faces(self, embedding1: np.ndarray, embedding2: np.ndarray, threshold: Optional[float] = None) -> Tuple[bool, float]:
        """Verify if two face embeddings belong to the same person"""
        try:
            if threshold is None:
                threshold = self.tolerance
            
            # Calculate face distance (lower is more similar)
            distance = face_recognition.face_distance([embedding1], embedding2)[0]
            
            # Convert distance to similarity score
            similarity = 1.0 - distance
            
            # Check if faces match
            is_match = distance <= threshold
            
            return is_match, similarity
            
        except Exception as e:
            print(f"Error in face verification: {str(e)}")
            return False, 0.0
    
    async def preprocess_image(self, image_data: bytes) -> Image.Image:
        """Preprocess image data for face detection"""
        try:
            # If image_data is base64 encoded, decode it
            if isinstance(image_data, str):
                # Remove data URL prefix if present
                if image_data.startswith('data:image'):
                    image_data = image_data.split(',')[1]
                image_data = base64.b64decode(image_data)
            
            # Open image with PIL
            image = Image.open(io.BytesIO(image_data))
            
            # Convert to RGB if necessary
            if image.mode != 'RGB':
                image = image.convert('RGB')
            
            # Resize image if too large (for performance)
            max_size = 1024
            if max(image.size) > max_size:
                image.thumbnail((max_size, max_size), Image.Resampling.LANCZOS)
            
            return image
            
        except Exception as e:
            print(f"Error in image preprocessing: {str(e)}")
            raise ValueError(f"Invalid image data: {str(e)}")
    
    async def compare_faces(self, known_encodings: List[np.ndarray], face_encoding: np.ndarray) -> Tuple[List[bool], List[float]]:
        """Compare a face encoding against known face encodings"""
        try:
            # Calculate distances
            distances = face_recognition.face_distance(known_encodings, face_encoding)
            
            # Convert to similarities
            similarities = 1.0 - distances
            
            # Check matches
            matches = distances <= self.tolerance
            
            return matches.tolist(), similarities.tolist()
            
        except Exception as e:
            print(f"Error in face comparison: {str(e)}")
            return [], []

