import sqlite3
import json
import os
from typing import List, Optional
from datetime import datetime
import uuid

from app.services.interfaces.contact_service import IContactService
from app.models.schemas import ContactInfo, UpdateContactRequest


class ContactService(IContactService):
    """SQLite-based contact management service"""
    
    def __init__(self, db_path: str):
        self.db_path = db_path
        self._init_database()
    
    def _init_database(self):
        """Initialize the SQLite database"""
        try:
            # Ensure directory exists
            os.makedirs(os.path.dirname(self.db_path), exist_ok=True)
            
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                cursor.execute("""
                    CREATE TABLE IF NOT EXISTS contacts (
                        contact_id TEXT PRIMARY KEY,
                        name TEXT NOT NULL,
                        relationship TEXT,
                        phone TEXT,
                        email TEXT,
                        notes TEXT,
                        created_at TEXT NOT NULL,
                        updated_at TEXT NOT NULL
                    )
                """)
                
                # Create index for faster searches
                cursor.execute("CREATE INDEX IF NOT EXISTS idx_contacts_name ON contacts(name)")
                cursor.execute("CREATE INDEX IF NOT EXISTS idx_contacts_created_at ON contacts(created_at)")
                
                conn.commit()
                
        except Exception as e:
            print(f"Error initializing database: {str(e)}")
    
    def _row_to_contact(self, row) -> ContactInfo:
        """Convert database row to ContactInfo object"""
        return ContactInfo(
            contact_id=row[0],
            name=row[1],
            relationship=row[2],
            phone=row[3],
            email=row[4],
            notes=row[5],
            created_at=datetime.fromisoformat(row[6]),
            updated_at=datetime.fromisoformat(row[7])
        )
    
    async def create_contact(self, contact_info: ContactInfo) -> ContactInfo:
        """Create a new contact"""
        try:
            # Generate ID if not provided or empty
            if not contact_info.contact_id or contact_info.contact_id.strip() == '':
                contact_info.contact_id = str(uuid.uuid4())
            
            # Set timestamps
            now = datetime.utcnow()
            contact_info.created_at = now
            contact_info.updated_at = now
            
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                cursor.execute("""
                    INSERT INTO contacts (
                        contact_id, name, relationship, phone, email, notes, created_at, updated_at
                    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """, (
                    contact_info.contact_id,
                    contact_info.name,
                    contact_info.relationship,
                    contact_info.phone,
                    contact_info.email,
                    contact_info.notes,
                    contact_info.created_at.isoformat(),
                    contact_info.updated_at.isoformat()
                ))
                conn.commit()
                
                return contact_info
                
        except Exception as e:
            print(f"Error creating contact: {str(e)}")
            raise
    
    async def get_contact_by_id(self, contact_id: str) -> Optional[ContactInfo]:
        """Get contact by ID"""
        try:
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                cursor.execute(
                    "SELECT * FROM contacts WHERE contact_id = ?",
                    (contact_id,)
                )
                
                row = cursor.fetchone()
                if row:
                    return self._row_to_contact(row)
                return None
                
        except Exception as e:
            print(f"Error getting contact by ID: {str(e)}")
            return None
    
    async def update_contact(self, contact_id: str, update_data: UpdateContactRequest) -> Optional[ContactInfo]:
        """Update existing contact"""
        try:
            # Get current contact
            current_contact = await self.get_contact_by_id(contact_id)
            if not current_contact:
                return None
            
            # Prepare update fields
            update_fields = []
            params = []
            
            if update_data.name is not None:
                update_fields.append("name = ?")
                params.append(update_data.name)
            
            if update_data.relationship is not None:
                update_fields.append("relationship = ?")
                params.append(update_data.relationship)
            
            if update_data.phone is not None:
                update_fields.append("phone = ?")
                params.append(update_data.phone)
            
            if update_data.email is not None:
                update_fields.append("email = ?")
                params.append(update_data.email)
            
            if update_data.notes is not None:
                update_fields.append("notes = ?")
                params.append(update_data.notes)
            
            if not update_fields:
                return current_contact
            
            # Add updated_at
            update_fields.append("updated_at = ?")
            params.append(datetime.utcnow().isoformat())
            params.append(contact_id)
            
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                query = f"UPDATE contacts SET {', '.join(update_fields)} WHERE contact_id = ?"
                cursor.execute(query, params)
                conn.commit()
                
                # Return updated contact
                return await self.get_contact_by_id(contact_id)
                
        except Exception as e:
            print(f"Error updating contact: {str(e)}")
            return None
    
    async def delete_contact(self, contact_id: str) -> bool:
        """Delete a contact"""
        try:
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                cursor.execute("DELETE FROM contacts WHERE contact_id = ?", (contact_id,))
                conn.commit()
                
                return cursor.rowcount > 0
                
        except Exception as e:
            print(f"Error deleting contact: {str(e)}")
            return False
    
    async def list_contacts(self, skip: int = 0, limit: int = 100, search: Optional[str] = None) -> List[ContactInfo]:
        """List contacts with pagination and search"""
        try:
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                
                if search:
                    query = """
                        SELECT * FROM contacts 
                        WHERE name LIKE ? OR relationship LIKE ? OR notes LIKE ?
                        ORDER BY name
                        LIMIT ? OFFSET ?
                    """
                    search_param = f"%{search}%"
                    params = (search_param, search_param, search_param, limit, skip)
                else:
                    query = "SELECT * FROM contacts ORDER BY name LIMIT ? OFFSET ?"
                    params = (limit, skip)
                
                cursor.execute(query, params)
                rows = cursor.fetchall()
                
                return [self._row_to_contact(row) for row in rows]
                
        except Exception as e:
            print(f"Error listing contacts: {str(e)}")
            return []
    
    async def get_contacts_count(self, search: Optional[str] = None) -> int:
        """Get total number of contacts"""
        try:
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                
                if search:
                    query = """
                        SELECT COUNT(*) FROM contacts 
                        WHERE name LIKE ? OR relationship LIKE ? OR notes LIKE ?
                    """
                    search_param = f"%{search}%"
                    params = (search_param, search_param, search_param)
                else:
                    query = "SELECT COUNT(*) FROM contacts"
                    params = ()
                
                cursor.execute(query, params)
                count = cursor.fetchone()[0]
                
                return count
                
        except Exception as e:
            print(f"Error getting contacts count: {str(e)}")
            return 0
    
    async def search_contacts_by_name(self, name: str, limit: int = 10) -> List[ContactInfo]:
        """Search contacts by name"""
        try:
            with sqlite3.connect(self.db_path) as conn:
                cursor = conn.cursor()
                cursor.execute("""
                    SELECT * FROM contacts 
                    WHERE name LIKE ?
                    ORDER BY name
                    LIMIT ?
                """, (f"%{name}%", limit))
                
                rows = cursor.fetchall()
                return [self._row_to_contact(row) for row in rows]
                
        except Exception as e:
            print(f"Error searching contacts by name: {str(e)}")
            return []

