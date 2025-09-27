from dependency_injector import containers, providers
from dependency_injector.wiring import Provide, inject

from app.services.interfaces.face_service import IFaceService
from app.services.interfaces.embedding_service import IEmbeddingService
from app.services.interfaces.contact_service import IContactService
from app.services.mobile_face_service import MobileFaceService
from app.services.faiss_embedding_service import FAISSEmbeddingService
from app.services.contact_service import ContactService
from app.core.config import settings


class Container(containers.DeclarativeContainer):
    """Dependency injection container"""
    
    # Configuration
    config = providers.Configuration()
    
    # Services
    face_service = providers.Singleton(
        MobileFaceService,
        model_name=settings.FACE_RECOGNITION_MODEL,
        tolerance=settings.FACE_RECOGNITION_TOLERANCE
    )
    
    embedding_service = providers.Singleton(
        FAISSEmbeddingService,
        index_path=settings.FAISS_INDEX_PATH,
        dimension=settings.EMBEDDING_DIMENSION
    )
    
    contact_service = providers.Singleton(
        ContactService,
        db_path=settings.CONTACTS_DB_PATH
    )


# Global container instance
container = Container()

