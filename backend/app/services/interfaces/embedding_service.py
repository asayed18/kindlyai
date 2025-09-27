from abc import ABC, abstractmethod
from typing import List, Optional, Tuple
import numpy as np

from app.models.schemas import ContactInfo


class IEmbeddingService(ABC):
    """Interface for face embedding storage and retrieval services"""
    
    @abstractmethod
    async def add_embedding(self, embedding: np.ndarray, contact_id: str, face_id: str) -> bool:
        """
        Add a face embedding to the storage
        
        Args:
            embedding: Face embedding vector
            contact_id: Associated contact ID
            face_id: Unique face ID
            
        Returns:
            Success status
        """
        pass
    
    @abstractmethod
    async def search_similar_embeddings(self, query_embedding: np.ndarray, top_k: int = 5, threshold: float = 0.6) -> List[Tuple[str, str, float]]:
        """
        Search for similar face embeddings
        
        Args:
            query_embedding: Query face embedding
            top_k: Number of top results to return
            threshold: Similarity threshold
            
        Returns:
            List of tuples (contact_id, face_id, similarity_score)
        """
        pass
    
    @abstractmethod
    async def remove_embedding(self, face_id: str) -> bool:
        """
        Remove a face embedding from storage
        
        Args:
            face_id: Face ID to remove
            
        Returns:
            Success status
        """
        pass
    
    @abstractmethod
    async def get_embeddings_by_contact(self, contact_id: str) -> List[Tuple[str, np.ndarray]]:
        """
        Get all embeddings for a specific contact
        
        Args:
            contact_id: Contact ID
            
        Returns:
            List of tuples (face_id, embedding)
        """
        pass
    
    @abstractmethod
    async def update_embedding(self, face_id: str, new_embedding: np.ndarray) -> bool:
        """
        Update an existing face embedding
        
        Args:
            face_id: Face ID to update
            new_embedding: New embedding vector
            
        Returns:
            Success status
        """
        pass
    
    @abstractmethod
    async def get_total_embeddings(self) -> int:
        """
        Get total number of stored embeddings
        
        Returns:
            Total count of embeddings
        """
        pass

