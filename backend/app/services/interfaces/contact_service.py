from abc import ABC, abstractmethod
from typing import List, Optional
from datetime import datetime

from app.models.schemas import ContactInfo, UpdateContactRequest


class IContactService(ABC):
    """Interface for contact management services"""
    
    @abstractmethod
    async def create_contact(self, contact_info: ContactInfo) -> ContactInfo:
        """
        Create a new contact
        
        Args:
            contact_info: Contact information
            
        Returns:
            Created contact with assigned ID
        """
        pass
    
    @abstractmethod
    async def get_contact_by_id(self, contact_id: str) -> Optional[ContactInfo]:
        """
        Get contact by ID
        
        Args:
            contact_id: Contact ID
            
        Returns:
            Contact information or None if not found
        """
        pass
    
    @abstractmethod
    async def update_contact(self, contact_id: str, update_data: UpdateContactRequest) -> Optional[ContactInfo]:
        """
        Update existing contact
        
        Args:
            contact_id: Contact ID
            update_data: Update data
            
        Returns:
            Updated contact or None if not found
        """
        pass
    
    @abstractmethod
    async def delete_contact(self, contact_id: str) -> bool:
        """
        Delete a contact
        
        Args:
            contact_id: Contact ID
            
        Returns:
            Success status
        """
        pass
    
    @abstractmethod
    async def list_contacts(self, skip: int = 0, limit: int = 100, search: Optional[str] = None) -> List[ContactInfo]:
        """
        List contacts with pagination and search
        
        Args:
            skip: Number of contacts to skip
            limit: Maximum number of contacts to return
            search: Optional search query
            
        Returns:
            List of contacts
        """
        pass
    
    @abstractmethod
    async def get_contacts_count(self, search: Optional[str] = None) -> int:
        """
        Get total number of contacts
        
        Args:
            search: Optional search query
            
        Returns:
            Total count of contacts
        """
        pass
    
    @abstractmethod
    async def search_contacts_by_name(self, name: str, limit: int = 10) -> List[ContactInfo]:
        """
        Search contacts by name
        
        Args:
            name: Name to search for
            limit: Maximum results
            
        Returns:
            List of matching contacts
        """
        pass

