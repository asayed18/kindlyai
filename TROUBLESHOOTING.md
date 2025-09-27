# Meminto - Troubleshooting Guide

## Docker Build Issues

### Flutter Segmentation Fault Fix ✅
**Issue**: Flutter crashes with segmentation fault in Docker.
**Cause**: Flutter doesn't like running as root user.
**Solution**: Non-root user configuration applied.

### Git Ownership Warnings ⚠️
**Issue**: `fatal: detected dubious ownership in repository at '/sdks/flutter'`
**Cause**: Git security feature preventing access to directories with different ownership.
**Solutions**:

1. **Primary Fix** (already applied):
   ```dockerfile
   RUN git config --global --add safe.directory '*'
   ```

2. **Alternative Simple Build**:
   ```bash
   make docker-build-simple
   ```

3. **Manual Fix** if issues persist:
   ```bash
   # Clean Docker cache completely
   docker system prune -a --volumes
   
   # Try the simple Dockerfile
   docker build -t meminto-frontend -f frontend/Dockerfile.simple ./frontend
   ```

### Platform Warnings
**Issue**: `FromPlatformFlagConstDisallowed` warnings.
**Status**: ✅ Fixed by removing explicit platform flags.

## Runtime Issues

### Backend Not Starting
**Symptoms**: Can't connect to http://localhost:8000
**Solutions**:
```bash
# Check if container is running
docker ps

# Check logs
docker logs meminto-backend

# Restart services
make docker-stop
make docker-run

# Check backend directly
make run-backend
```

### Frontend Not Loading
**Symptoms**: Can't access http://localhost
**Solutions**:
```bash
# Check nginx logs
docker logs meminto-frontend

# Rebuild with simple dockerfile
make docker-build-simple

# Test frontend locally
make run-frontend
```

### API Connection Issues
**Symptoms**: Frontend can't connect to backend API
**Solutions**:
```bash
# Check network connectivity
docker network ls
docker network inspect meminto_meminto-network

# Test API directly
curl http://localhost:8000/health

# Check CORS settings in backend
```

## Development Issues

### Flutter Not Found
```bash
# Install Flutter
# macOS:
brew install --cask flutter

# Linux:
snap install flutter --classic

# Verify installation
flutter doctor
```

### Python Dependencies Issues
```bash
# Recreate virtual environment
cd backend
rm -rf venv
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt
```

### Face Recognition Library Issues
**Issue**: face_recognition installation fails
**Solutions**:
```bash
# macOS:
brew install cmake
pip install dlib
pip install face_recognition

# Ubuntu/Debian:
sudo apt-get install build-essential cmake
sudo apt-get install libopenblas-dev liblapack-dev
sudo apt-get install libx11-dev libgtk-3-dev
pip install dlib
pip install face_recognition

# Windows:
# Use conda environment or install Visual Studio Build Tools
conda install -c conda-forge dlib
pip install face_recognition
```

## Quick Fixes

### Complete Clean Reset
```bash
# Stop everything
make docker-stop
docker system prune -a --volumes

# Clean local builds
make clean

# Fresh installation
make fresh-install
make docker-build
make docker-run
```

### Check System Health
```bash
# Check dependencies
make check-deps

# Health check running services  
make health

# View all logs
docker-compose logs -f
```

### Alternative Run Methods

If Docker fails completely:
```bash
# Run manually
make install
make setup

# Terminal 1:
make run-backend

# Terminal 2: 
make run-frontend
```

## Getting Help

### Debug Information to Collect
```bash
# System information
make check-deps
flutter doctor
python --version
docker --version

# Service status
docker ps -a
docker images
make health

# Logs
docker logs meminto-backend
docker logs meminto-frontend
```

### Common Log Errors

1. **"Port already in use"**:
   ```bash
   # Kill processes using the ports
   lsof -ti:8000 | xargs kill -9
   lsof -ti:80 | xargs kill -9
   ```

2. **"Permission denied"**:
   ```bash
   # Fix permissions
   sudo chown -R $USER:$USER .
   ```

3. **"No space left on device"**:
   ```bash
   # Clean Docker
   docker system prune -a --volumes
   ```

### Contact & Support

For additional help:
1. Check the logs first: `docker logs <container-name>`
2. Try the alternative build: `make docker-build-simple`
3. Test components individually: `make run-backend` and `make run-frontend`
4. Reset everything: Complete Clean Reset steps above
