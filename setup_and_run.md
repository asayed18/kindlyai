# Meminto - Setup and Run Guide

This guide will help you set up and run the Meminto Memory Assistant application.

## 🚀 Quick Start with Makefile

The easiest way to get started is using the provided Makefile:

```bash
# See all available commands
make help

# Quick setup everything
make quickstart

# Install dependencies
make install

# Run development environment
make dev
```

## Prerequisites

### Backend Requirements
- Python 3.8 or higher
- pip (Python package installer)

### Frontend Requirements  
- Flutter SDK (3.10.0 or higher)
- Dart SDK
- For mobile: Android Studio or Xcode
- For web: Chrome browser

## Backend Setup

### Using Makefile (Recommended)
```bash
# Install backend dependencies
make install-backend

# Run backend server
make run-backend
```

### Manual Setup
1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Create virtual environment (recommended):**
   ```bash
   python -m venv venv
   
   # On macOS/Linux:
   source venv/bin/activate
   
   # On Windows:
   venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Create necessary directories:**
   ```bash
   mkdir -p data uploads embeddings
   ```

5. **Run the backend server:**
   ```bash
   python run_backend.py
   ```

The backend will be available at:
- API: http://localhost:8000
- Documentation: http://localhost:8000/docs
- Alternative docs: http://localhost:8000/redoc

## Frontend Setup

### Using Makefile (Recommended)
```bash
# Install frontend dependencies
make install-frontend

# Run web app
make run-frontend

# Run mobile app
make run-mobile

# Build for production
make build
```

### Manual Setup
1. **Navigate to frontend directory:**
   ```bash
   cd frontend
   ```

2. **Get Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   
   For web:
   ```bash
   flutter run -d chrome
   ```
   
   For mobile (with device/emulator connected):
   ```bash
   flutter run
   ```
   
   For specific platform:
   ```bash
   # Android
   flutter run -d android
   
   # iOS (macOS only)
   flutter run -d ios
   ```

## API Endpoints

### Health Check
- `GET /health` - Check API health
- `GET /` - API information

### Face Detection
- `POST /api/v1/faces/detect` - Detect faces in image (no recognition)
- `POST /api/v1/faces/recognize` - Detect and recognize faces
- `POST /api/v1/faces/register` - Register new face with contact
- `POST /api/v1/faces/upload` - Upload file and recognize

### Contact Management
- `GET /api/v1/contacts/` - List contacts (with pagination/search)
- `GET /api/v1/contacts/{contact_id}` - Get specific contact
- `POST /api/v1/contacts/` - Create new contact
- `PUT /api/v1/contacts/{contact_id}` - Update contact
- `DELETE /api/v1/contacts/{contact_id}` - Delete contact
- `GET /api/v1/contacts/search/{name}` - Search contacts by name

## Features

### Backend Features
- **Interface-based Architecture**: Services are replaceable through dependency injection
- **MobileFace Service**: Face detection using face_recognition library
- **FAISS Integration**: Vector storage for face embeddings
- **Contact Management**: SQLite-based contact storage
- **REST API**: Full CRUD operations with FastAPI
- **Auto Documentation**: Swagger/OpenAPI docs

### Frontend Features
- **Cross-platform**: Mobile and web support with Flutter
- **Camera Integration**: Real-time face detection and capture
- **Face Detection**: Visual overlay of detected faces
- **Contact Management**: Add, edit, delete contacts
- **Face Registration**: Associate faces with contacts
- **Search & Filter**: Find contacts quickly
- **Responsive UI**: Modern Material Design

## Usage Workflow

1. **Start Backend**: Run the FastAPI server
2. **Start Frontend**: Launch Flutter app
3. **Add Contacts**: Create contact information
4. **Register Faces**: Take photos and associate with contacts
5. **Recognize Faces**: Use camera or upload images to identify people

## Troubleshooting

### Backend Issues
- **Port already in use**: Change port in `run_backend.py` or kill existing process
- **Missing dependencies**: Ensure all pip packages are installed
- **Permission errors**: Check file permissions for data directories

### Frontend Issues
- **Flutter not found**: Install Flutter SDK and add to PATH
- **Dependencies issues**: Run `flutter clean` then `flutter pub get`
- **Camera not working**: Check permissions and device compatibility
- **Network errors**: Ensure backend is running and accessible

### Common Issues
- **CORS errors**: Backend already configured for common frontend ports
- **Face recognition not working**: Ensure good lighting and clear face images
- **Database errors**: Check if data directory is writable

## Configuration

### Backend Configuration
Edit values in `backend/app/core/config.py` or set environment variables:

- `API_V1_STR`: API version prefix (default: "/api/v1")
- `FACE_RECOGNITION_MODEL`: "hog" (faster) or "cnn" (more accurate)
- `FACE_RECOGNITION_TOLERANCE`: Face matching sensitivity (0.0-1.0)
- `FAISS_INDEX_PATH`: Path to FAISS vector index
- `CONTACTS_DB_PATH`: SQLite database path

### Frontend Configuration
Edit `frontend/lib/core/constants/app_constants.dart`:

- `apiBaseUrl`: Backend API URL
- `faceDetectionConfidenceThreshold`: Minimum confidence for face detection
- `maxImageSize`: Maximum image resolution for processing

## 🐳 Docker Setup

### Using Docker Compose (Recommended for Production)
```bash
# Using Makefile
make docker-build
make docker-run

# Or directly
docker-compose up --build
```

### Manual Docker Commands
```bash
# Build images
docker build -t meminto-backend ./backend
docker build -t meminto-frontend ./frontend

# Run containers
docker run -d -p 8000:8000 meminto-backend
docker run -d -p 80:80 meminto-frontend
```

## 🛠️ Makefile Commands Reference

### Installation & Setup
- `make help` - Show all available commands
- `make install` - Install all dependencies
- `make setup` - Complete project setup
- `make quickstart` - Quick setup for new users

### Running & Development
- `make run` - Run both backend and frontend
- `make dev` - Development mode with hot reload
- `make run-backend` - Run only backend
- `make run-frontend` - Run only frontend (web)
- `make run-mobile` - Run mobile app

### Building
- `make build` - Build for production
- `make build-web` - Build web app
- `make build-android` - Build Android APK
- `make build-ios` - Build iOS app

### Maintenance
- `make clean` - Clean all build files
- `make format` - Format code
- `make lint` - Run linters
- `make test` - Run tests

### Docker
- `make docker-build` - Build Docker images
- `make docker-run` - Run with Docker Compose
- `make docker-stop` - Stop containers

### Utilities
- `make check-deps` - Check system dependencies
- `make health` - Check running services
- `make reset-db` - Reset database

## Development

### Adding New Services
1. Create interface in `backend/app/services/interfaces/`
2. Implement service in `backend/app/services/`
3. Register in `backend/app/core/container.py`
4. Use dependency injection in API endpoints

### Extending Frontend
1. Add new screens in `frontend/lib/screens/`
2. Create widgets in `frontend/lib/widgets/`
3. Add providers in `frontend/lib/providers/`
4. Update navigation as needed

### Development Workflow
```bash
# Fresh development setup
make fresh-install

# Format code before committing
make format

# Run tests
make test

# Check health of running services
make health
```

## Architecture

```
Meminto/
├── backend/                 # FastAPI backend
│   ├── app/
│   │   ├── api/v1/         # API routes
│   │   ├── core/           # Configuration, DI
│   │   ├── models/         # Pydantic schemas
│   │   └── services/       # Business logic
│   │       └── interfaces/ # Service interfaces
│   ├── data/               # Storage (SQLite, FAISS)
│   └── requirements.txt    # Dependencies
└── frontend/               # Flutter frontend
    ├── lib/
    │   ├── core/           # App configuration
    │   ├── models/         # Data models
    │   ├── providers/      # State management
    │   ├── screens/        # UI screens
    │   ├── services/       # API services
    │   └── widgets/        # Reusable components
    └── pubspec.yaml        # Dependencies
```
