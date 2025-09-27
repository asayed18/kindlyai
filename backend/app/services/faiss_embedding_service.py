import faiss
import numpy as np
import json
import os
from typing import List, Optional, Tuple, Dict
import pickle

from app.services.interfaces.embedding_service import IEmbeddingService


class FAISSEmbeddingService(IEmbeddingService):
    """FAISS-based embedding storage and retrieval service"""
    
    def __init__(self, index_path: str, dimension: int = 128):
        self.index_path = index_path
        self.dimension = dimension
        self.metadata_path = index_path.replace('.index', '_metadata.json')
        
        # Initialize FAISS index
        self.index = None
        self.metadata: Dict[int, Dict[str, str]] = {}  # Maps FAISS index to metadata
        self.face_id_to_index: Dict[str, int] = {}  # Maps face_id to FAISS index
        self.next_index = 0
        
        self._load_or_create_index()
    
    def _load_or_create_index(self):
        """Load existing index or create new one"""
        try:
            if os.path.exists(self.index_path):
                # Load existing index
                self.index = faiss.read_index(self.index_path)
                print(f"Loaded FAISS index with {self.index.ntotal} vectors")
                
                # Load metadata
                if os.path.exists(self.metadata_path):
                    with open(self.metadata_path, 'r') as f:
                        data = json.load(f)
                        self.metadata = {int(k): v for k, v in data['metadata'].items()}
                        self.face_id_to_index = data['face_id_to_index']
                        self.next_index = data['next_index']
                        
            else:
                # Create new index
                # Using L2 distance (Euclidean)
                self.index = faiss.IndexFlatL2(self.dimension)
                print(f"Created new FAISS index with dimension {self.dimension}")
                self._save_index()
                
        except Exception as e:
            print(f"Error loading/creating FAISS index: {str(e)}")
            # Fallback: create new index
            self.index = faiss.IndexFlatL2(self.dimension)
    
    def _save_index(self):
        """Save index and metadata to disk"""
        try:
            # Ensure directory exists
            os.makedirs(os.path.dirname(self.index_path), exist_ok=True)
            
            # Save FAISS index
            faiss.write_index(self.index, self.index_path)
            
            # Save metadata
            metadata_data = {
                'metadata': {str(k): v for k, v in self.metadata.items()},
                'face_id_to_index': self.face_id_to_index,
                'next_index': self.next_index
            }
            
            with open(self.metadata_path, 'w') as f:
                json.dump(metadata_data, f, indent=2)
                
        except Exception as e:
            print(f"Error saving FAISS index: {str(e)}")
    
    async def add_embedding(self, embedding: np.ndarray, contact_id: str, face_id: str) -> bool:
        """Add a face embedding to the storage"""
        try:
            # Ensure embedding is correct shape
            if embedding.shape[0] != self.dimension:
                print(f"Warning: Embedding dimension {embedding.shape[0]} doesn't match expected {self.dimension}")
                # Resize embedding if needed
                if embedding.shape[0] > self.dimension:
                    embedding = embedding[:self.dimension]
                else:
                    # Pad with zeros
                    padded = np.zeros(self.dimension)
                    padded[:embedding.shape[0]] = embedding
                    embedding = padded
            
            # Reshape for FAISS
            embedding = embedding.reshape(1, -1).astype('float32')
            
            # Add to index
            current_index = self.next_index
            self.index.add(embedding)
            
            # Store metadata
            self.metadata[current_index] = {
                'contact_id': contact_id,
                'face_id': face_id
            }
            self.face_id_to_index[face_id] = current_index
            self.next_index += 1
            
            # Save changes
            self._save_index()
            
            return True
            
        except Exception as e:
            print(f"Error adding embedding: {str(e)}")
            return False
    
    async def search_similar_embeddings(self, query_embedding: np.ndarray, top_k: int = 5, threshold: float = 0.6) -> List[Tuple[str, str, float]]:
        """Search for similar face embeddings"""
        try:
            if self.index.ntotal == 0:
                return []
            
            # Ensure embedding is correct shape
            if query_embedding.shape[0] != self.dimension:
                if query_embedding.shape[0] > self.dimension:
                    query_embedding = query_embedding[:self.dimension]
                else:
                    padded = np.zeros(self.dimension)
                    padded[:query_embedding.shape[0]] = query_embedding
                    query_embedding = padded
            
            # Reshape for FAISS
            query_embedding = query_embedding.reshape(1, -1).astype('float32')
            
            # Search
            distances, indices = self.index.search(query_embedding, min(top_k, self.index.ntotal))
            
            results = []
            for i, (distance, idx) in enumerate(zip(distances[0], indices[0])):
                if idx == -1:  # No more results
                    break
                
                # Convert distance to similarity (for L2 distance, lower is better)
                # We'll use a simple conversion: similarity = 1 / (1 + distance)
                similarity = 1.0 / (1.0 + distance)
                
                if similarity >= threshold:
                    metadata = self.metadata.get(idx, {})
                    contact_id = metadata.get('contact_id', '')
                    face_id = metadata.get('face_id', '')
                    
                    if contact_id and face_id:
                        results.append((contact_id, face_id, similarity))
            
            return results
            
        except Exception as e:
            print(f"Error searching embeddings: {str(e)}")
            return []
    
    async def remove_embedding(self, face_id: str) -> bool:
        """Remove a face embedding from storage"""
        try:
            if face_id not in self.face_id_to_index:
                return False
            
            # Note: FAISS doesn't support direct removal of vectors
            # We'll mark it as removed in metadata and rebuild index periodically
            # For now, we'll remove from metadata only
            
            index_to_remove = self.face_id_to_index[face_id]
            
            # Remove from metadata
            if index_to_remove in self.metadata:
                del self.metadata[index_to_remove]
            
            del self.face_id_to_index[face_id]
            
            # Save changes
            self._save_index()
            
            return True
            
        except Exception as e:
            print(f"Error removing embedding: {str(e)}")
            return False
    
    async def get_embeddings_by_contact(self, contact_id: str) -> List[Tuple[str, np.ndarray]]:
        """Get all embeddings for a specific contact"""
        try:
            results = []
            
            for idx, metadata in self.metadata.items():
                if metadata.get('contact_id') == contact_id:
                    face_id = metadata.get('face_id')
                    if face_id:
                        # Reconstruct embedding from index
                        # Note: This is not directly supported by FAISS
                        # We'd need to store embeddings separately for this functionality
                        # For now, return empty embedding
                        empty_embedding = np.zeros(self.dimension)
                        results.append((face_id, empty_embedding))
            
            return results
            
        except Exception as e:
            print(f"Error getting embeddings by contact: {str(e)}")
            return []
    
    async def update_embedding(self, face_id: str, new_embedding: np.ndarray) -> bool:
        """Update an existing face embedding"""
        try:
            if face_id not in self.face_id_to_index:
                return False
            
            # Get metadata
            index = self.face_id_to_index[face_id]
            metadata = self.metadata.get(index, {})
            contact_id = metadata.get('contact_id', '')
            
            if not contact_id:
                return False
            
            # Remove old embedding
            await self.remove_embedding(face_id)
            
            # Add new embedding
            return await self.add_embedding(new_embedding, contact_id, face_id)
            
        except Exception as e:
            print(f"Error updating embedding: {str(e)}")
            return False
    
    async def get_total_embeddings(self) -> int:
        """Get total number of stored embeddings"""
        try:
            return len(self.metadata)
        except Exception as e:
            print(f"Error getting total embeddings: {str(e)}")
            return 0
    
    async def rebuild_index(self):
        """Rebuild the FAISS index (useful for cleaning up removed embeddings)"""
        try:
            # This would require storing original embeddings
            # For now, just log that rebuild is needed
            print("Index rebuild requested - not implemented in current version")
            
        except Exception as e:
            print(f"Error rebuilding index: {str(e)}")

