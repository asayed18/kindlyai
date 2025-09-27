# Docker Build Fix Notes

## Issues Fixed:

### 1. Flutter Segmentation Fault
**Problem**: Flutter was crashing with segfault when running as root in Docker container.
**Solution**: 
- Created non-root user `flutteruser` (UID 1000)
- Run all Flutter commands as this user
- Use `--chown` when copying files to maintain proper ownership

### 2. Platform Flag Warning
**Problem**: `FROM --platform=linux/amd64` was causing warnings about constant platform values.
**Solution**: 
- Removed explicit platform flags
- Let Docker handle platform detection automatically

### 3. Missing Web Assets
**Problem**: Flutter web build was missing required web assets.
**Solution**:
- Created `frontend/web/index.html` with proper Flutter web structure
- Added `frontend/web/manifest.json` for PWA support
- Created icons directory structure

### 4. Container Networking
**Problem**: Services couldn't communicate properly.
**Solution**:
- Added dedicated Docker network `meminto-network`
- Configured both services to use the same network

## Updated Docker Structure:

```
Frontend Build Process:
1. Use cirrusci/flutter:stable as base
2. Create non-root user (flutteruser)
3. Copy files with proper ownership
4. Run flutter pub get as non-root user
5. Build web app
6. Copy to nginx alpine for serving

Backend Build Process:
1. Use python:3.11-slim
2. Install system dependencies for face_recognition
3. Copy and install Python requirements
4. Copy application code
5. Run on port 8000
```

## Test Commands:

```bash
# Clean build test
make clean
make docker-build
make docker-run

# Check running containers
docker ps

# View logs
docker logs meminto-backend
docker logs meminto-frontend

# Access points:
# - Frontend: http://localhost
# - Backend: http://localhost:8000
# - API Docs: http://localhost:8000/docs
```

## Troubleshooting:

If build still fails:
1. Ensure pubspec.lock exists: `cd frontend && flutter pub get`
2. Clear Docker cache: `docker system prune -a`
3. Check Flutter in container: `docker run --rm cirrusci/flutter:stable flutter --version`
4. Verify user permissions: `docker run --rm cirrusci/flutter:stable whoami`
