# Meminto - Memory Assistant Application

A comprehensive application designed to help people with memory issues identify faces and store contact information. The project provides a complete solution with a FastAPI backend and Flutter frontend supporting both mobile and web platforms.

## 🚀 Features

### Core Functionality
- **Face Detection & Recognition**: Advanced face detection with confidence scoring
- **Real-time Camera Processing**: Live camera integration for instant face recognition  
- **Contact Management**: Complete CRUD operations for contact information
- **Face Registration**: Associate unknown faces with new contacts
- **Cross-platform Support**: Mobile (iOS/Android) and web support
- **Visual Face Overlays**: Real-time face detection visualization

### Technical Features
- **Interface-based Architecture**: Easily replaceable services via dependency injection
- **Vector Storage**: FAISS integration for efficient face embedding storage
- **RESTful API**: Complete REST API with automatic documentation
- **Modern UI**: Material Design 3 with light/dark theme support
- **State Management**: Robust state management with Provider pattern
- **Error Handling**: Comprehensive error handling and user feedback

## 🏗️ Architecture

### Backend (FastAPI)
- **Interface-based Design**: Modular services with dependency injection
- **MobileFace Service**: Face detection using face_recognition library
- **FAISS Service**: Vector similarity search for face embeddings
- **Contact Service**: SQLite-based contact storage
- **Automatic Documentation**: Swagger/OpenAPI integration

### Frontend (Flutter) 
- **Cross-platform**: Single codebase for mobile and web
- **Camera Integration**: Native camera access with controls
- **Face Detection UI**: Visual overlays and result displays
- **Contact Management**: Comprehensive contact CRUD interface
- **Responsive Design**: Adaptive layouts for different screen sizes

## 📦 Quick Setup

### Using Makefile (Recommended) ⚡
```bash
# Complete setup and run development environment
make quickstart
make dev

# Or step by step:
make install    # Install all dependencies
make setup      # Create directories
make run        # Run both backend and frontend
```

### Manual Setup
```bash
# Backend
cd backend && pip install -r requirements.txt && python run_backend.py

# Frontend (in another terminal)
cd frontend && flutter pub get && flutter run -d chrome
```

### Docker Setup 🐳
```bash
make docker-build
make docker-run
```

**Access Points:**
- 🌐 Backend API: http://localhost:8000
- 📱 Frontend App: http://localhost (web) or mobile app
- 📖 API Docs: http://localhost:8000/docs

## 📖 Detailed Setup

See [setup_and_run.md](setup_and_run.md) for comprehensive setup instructions, troubleshooting, and configuration options.

## 🎯 Usage

1. **Start the backend** server (FastAPI)
2. **Launch the frontend** app (Flutter)
3. **Add contacts** with their information
4. **Register faces** by taking photos and associating them with contacts
5. **Recognize faces** using camera or by uploading images
6. **Manage contacts** through the intuitive interface

## 📁 Project Structure

```
Meminto_2/
├── backend/                     # FastAPI Backend
│   ├── app/
│   │   ├── api/v1/endpoints/   # REST API endpoints
│   │   ├── core/               # Configuration & DI
│   │   ├── models/             # Pydantic schemas
│   │   └── services/           # Business logic
│   │       └── interfaces/     # Service interfaces
│   ├── main.py                 # App entry point
│   └── requirements.txt        # Dependencies
├── frontend/                   # Flutter Frontend  
│   ├── lib/
│   │   ├── screens/           # UI screens
│   │   ├── widgets/           # Reusable components
│   │   ├── providers/         # State management
│   │   ├── services/          # API communication
│   │   └── models/            # Data models
│   └── pubspec.yaml           # Dependencies
└── README.md                  # This file
```

## 🛠️ API Endpoints

### Face Operations
- `POST /api/v1/faces/detect` - Detect faces in image
- `POST /api/v1/faces/recognize` - Recognize faces and match contacts
- `POST /api/v1/faces/register` - Register new face with contact
- `POST /api/v1/faces/upload` - Upload file and process

### Contact Management
- `GET /api/v1/contacts/` - List contacts (paginated)
- `POST /api/v1/contacts/` - Create new contact
- `GET /api/v1/contacts/{id}` - Get specific contact
- `PUT /api/v1/contacts/{id}` - Update contact
- `DELETE /api/v1/contacts/{id}` - Delete contact

**Full API Documentation:** http://localhost:8000/docs

## 🔧 Key Technologies

### Backend
- **FastAPI** - Modern Python web framework
- **face_recognition** - Face detection and recognition
- **FAISS** - Vector similarity search
- **SQLite** - Contact database
- **dependency-injector** - Dependency injection

### Frontend
- **Flutter** - Cross-platform UI framework
- **Provider** - State management
- **Camera** - Native camera integration
- **Material Design 3** - Modern UI components

## 🎨 Interface-Based Design

The backend follows interface-based architecture principles:

- **IFaceService**: Face detection and recognition interface
- **IEmbeddingService**: Vector storage and similarity search interface  
- **IContactService**: Contact management interface

This design allows easy replacement of implementations (e.g., switching from face_recognition to a different ML library) without changing the API layer.

## 📱 Screenshots & Demo

The application provides:
- **Dashboard** with quick actions and statistics
- **Camera screen** with real-time face detection
- **Face detection results** with visual overlays
- **Contact management** with search and filtering
- **Face registration** for unknown persons

## 🤝 Contributing

This project demonstrates:
- Modern API development with FastAPI
- Cross-platform mobile development with Flutter
- Computer vision integration
- Interface-based architecture
- State management patterns
- RESTful API design

## 📄 Documentation

- [Setup Guide](setup_and_run.md) - Comprehensive setup instructions
- [Project Summary](project_summary.md) - Detailed technical overview
- [API Documentation](http://localhost:8000/docs) - Interactive API docs (when server is running)

## 🚀 Future Enhancements

- Video processing support
- Cloud storage integration
- Advanced analytics and insights
- Multi-language support
- Authentication and security features
- Offline operation capabilities

---

**Meminto** - Making face recognition accessible for memory assistance 🧠✨

