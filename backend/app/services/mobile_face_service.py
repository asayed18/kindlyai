import numpy as np
from PIL import Image
from typing import List, Optional, Tuple
import io
import base64
import cv2
import os

from app.services.interfaces.face_service import IFaceService
from app.models.schemas import FaceDetection

# Try to import MXNet and GluonCV (optional)
try:
    import mxnet as mx
    from gluoncv import model_zoo
    from gluoncv.data.transforms import presets
    from gluoncv.utils import try_import_dali
    MXNET_AVAILABLE = True
    print("🤖 MXNet and GluonCV imported successfully")
except Exception as e:
    print(f"⚠️  MXNet/GluonCV not available: {e}")
    MXNET_AVAILABLE = False
    mx = None
    model_zoo = None
    presets = None
    try_import_dali = None


class MobileFaceService(IFaceService):
    """MobileFace service implementation with fallback to face_recognition"""
    
    def __init__(self, model_name: str = "mobilefacenet", tolerance: float = 0.85):
        self.model_name = model_name
        self.tolerance = tolerance
        
        # Initialize MXNet context if available
        if MXNET_AVAILABLE:
            self.ctx = mx.cpu()
        else:
            self.ctx = None
        
        # Initialize models
        self._init_models()
    
    def _init_models(self):
        """Initialize MobileFace models with graceful fallback"""
        self._mobileface_available = False
        
        if MXNET_AVAILABLE:
            try:
                # TODO: Load actual MobileFace models when available
                print("🤖 MXNet available - MobileFace models ready for integration")
                self._mobileface_available = False  # Set to True when models are loaded
            except Exception as e:
                print(f"⚠️  MobileFace model loading failed: {e}")
        
        # Try to use face_recognition as fallback
        try:
            import face_recognition
            self._fallback_to_face_recognition = True
            print("✅ Using face_recognition library as fallback")
            
        except ImportError:
            print("❌ face_recognition not available either")
            self._fallback_to_face_recognition = False
            raise RuntimeError("Neither MobileFace nor face_recognition is available")
    
    async def detect_faces(self, image: Image.Image) -> List[FaceDetection]:
        """Detect faces using MobileFace optimized models or fallback"""
        try:
            if self._mobileface_available:
                return await self._detect_faces_mobileface(image)
            elif self._fallback_to_face_recognition:
                return await self._detect_faces_fallback(image)
            else:
                raise RuntimeError("No face detection method available")
        except Exception as e:
            print(f"Error in face detection: {str(e)}")
            return []
    
    async def _detect_faces_mobileface(self, image: Image.Image) -> List[FaceDetection]:
        """MobileFace optimized face detection (TODO: implement with actual models)"""
        # TODO: Implement MobileFace detection when models are downloaded
        print("🚧 MobileFace detection not yet implemented")
        return []
    
    async def _detect_faces_fallback(self, image: Image.Image) -> List[FaceDetection]:
        """Fallback using face_recognition library"""
        import face_recognition
        
        # Convert PIL image to numpy array
        image_array = np.array(image)
        
        # Detect face locations using HOG (faster) or CNN (more accurate)
        model = "hog" if self.model_name == "mobilefacenet" else self.model_name
        face_locations = face_recognition.face_locations(image_array, model=model)
        
        detections = []
        for i, location in enumerate(face_locations):
            # face_recognition returns (top, right, bottom, left)
            top, right, bottom, left = location
            
            # Calculate confidence (simplified - face_recognition doesn't provide confidence scores)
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
    
    async def extract_face_embedding(self, image: Image.Image, face_location: Optional[Tuple[int, int, int, int]] = None) -> Optional[np.ndarray]:
        """Extract face embedding using MobileFace (with fallback)"""
        try:
            if self._mobileface_available:
                return await self._extract_embedding_mobileface(image, face_location)
            elif self._fallback_to_face_recognition:
                return await self._extract_embedding_fallback(image, face_location)
            else:
                raise RuntimeError("No embedding extraction method available")
        except Exception as e:
            print(f"Error in face embedding extraction: {str(e)}")
            return None
    
    async def _extract_embedding_mobileface(self, image: Image.Image, face_location: Optional[Tuple[int, int, int, int]] = None) -> Optional[np.ndarray]:
        """MobileFace optimized embedding extraction (TODO: implement)"""
        # TODO: Implement MobileFace embedding when models are available
        print("🚧 MobileFace embedding not yet implemented")
        return None
    
    async def _extract_embedding_fallback(self, image: Image.Image, face_location: Optional[Tuple[int, int, int, int]] = None) -> Optional[np.ndarray]:
        """Fallback embedding extraction using face_recognition"""
        import face_recognition
        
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
    
    async def verify_faces(self, embedding1: np.ndarray, embedding2: np.ndarray, threshold: Optional[float] = None) -> Tuple[bool, float]:
        """Verify if two face embeddings belong to the same person"""
        try:
            if threshold is None:
                threshold = self.tolerance
            
            if self._mobileface_available:
                # TODO: Implement MobileFace similarity calculation
                # For now, use cosine similarity
                dot_product = np.dot(embedding1, embedding2)
                norm1 = np.linalg.norm(embedding1)
                norm2 = np.linalg.norm(embedding2)
                similarity = dot_product / (norm1 * norm2)
                is_match = similarity >= threshold
            elif self._fallback_to_face_recognition:
                import face_recognition
                # Calculate face distance (lower is more similar)
                distance = face_recognition.face_distance([embedding1], embedding2)[0]
                
                # Convert distance to similarity score
                similarity = 1.0 - distance
                
                # Check if faces match
                is_match = distance <= threshold
            else:
                raise RuntimeError("No face verification method available")
            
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
            if self._mobileface_available:
                # TODO: Implement MobileFace batch comparison
                # For now, use cosine similarity
                similarities = []
                matches = []
                
                for known_encoding in known_encodings:
                    dot_product = np.dot(known_encoding, face_encoding)
                    norm1 = np.linalg.norm(known_encoding)
                    norm2 = np.linalg.norm(face_encoding)
                    similarity = dot_product / (norm1 * norm2)
                    similarities.append(similarity)
                    matches.append(similarity >= self.tolerance)
                
                return matches, similarities
            elif self._fallback_to_face_recognition:
                import face_recognition
                # Calculate distances
                distances = face_recognition.face_distance(known_encodings, face_encoding)
                
                # Convert to similarities
                similarities = 1.0 - distances
                
                # Check matches
                matches = distances <= self.tolerance
                
                return matches.tolist(), similarities.tolist()
            else:
                raise RuntimeError("No face comparison method available")
            
        except Exception as e:
            print(f"Error in face comparison: {str(e)}")
            return [], []

