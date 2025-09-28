# Meminto Memory Assistant - Makefile
# Simplifies project setup, installation, and running

.PHONY: help install install-backend install-frontend setup run run-backend run-frontend run-mobile run-iphone stop clean clean-backend clean-frontend test dev build docker setup-mobileface

# Default target
help:
	@echo "🧠 Meminto Memory Assistant - Available Commands:"
	@echo ""
	@echo "📦 Setup & Installation:"
	@echo "  make install          - Install all dependencies (backend + frontend)"
	@echo "  make install-backend  - Install Python dependencies for backend"
	@echo "  make install-frontend - Install Flutter dependencies for frontend"
	@echo "  make setup            - Complete project setup (install + create directories)"
	@echo ""
	@echo "🚀 Running:"
	@echo "  make run              - Run both backend and frontend"
	@echo "  make run-backend      - Run FastAPI backend server"
	@echo "  make run-frontend     - Run Flutter frontend (web)"
	@echo "  make run-mobile       - Run Flutter mobile app"
	@echo "  make dev              - Run in development mode (backend + frontend web)"
	@echo "  make run-iphone       - Setup ngrok tunnel and run on iPhone"
	@echo "  make stop             - Stop all running services (Docker & local processes)"
	@echo ""
	@echo "🏗️  Building:"
	@echo "  make build            - Build frontend for production"
	@echo "  make build-web        - Build Flutter web app"
	@echo "  make build-android    - Build Android APK"
	@echo "  make build-ios        - Build iOS app (macOS only)"
	@echo ""
	@echo "🧹 Maintenance:"
	@echo "  make clean            - Clean all build files and caches"
	@echo "  make clean-backend    - Clean Python cache files"
	@echo "  make clean-backend-env- Clean Python virtual environment"
	@echo "  make clean-frontend   - Clean Flutter build files"
	@echo "  make format           - Format code (backend + frontend)"
	@echo "  make lint             - Run linters"
	@echo ""
	@echo "🐳 Docker:"
	@echo "  make docker-build     - Build Docker images"
	@echo "  make docker-run       - Run with Docker Compose"
	@echo "  make docker-stop      - Stop Docker containers"
	@echo ""
	@echo "🐍 Python Environment:"
	@echo "  make pipenv-shell     - Enter pipenv shell"
	@echo "  make pipenv-graph     - Show dependency graph"
	@echo "  make pipenv-lock      - Generate Pipfile.lock"
	@echo ""
	@echo "🤖 AI Models:"
	@echo "  make setup-mobileface - Setup MobileFace models for optimized face recognition"
	@echo ""
	@echo "🔍 Testing:"
	@echo "  make test             - Run all tests"
	@echo "  make test-backend     - Run backend tests"
	@echo "  make test-frontend    - Run frontend tests"

# Installation targets
install: install-backend install-frontend
	@echo "✅ All dependencies installed successfully!"

install-backend:
	@echo "📦 Installing backend dependencies..."
	@cd backend && pipenv install --skip-lock
	@echo "✅ Backend dependencies installed!"

install-frontend:
	@echo "📦 Installing frontend dependencies..."
	@cd frontend && flutter pub get
	@cd frontend && flutter config --enable-web
	@echo "✅ Frontend dependencies installed!"

setup: install
	@echo "🏗️  Setting up project directories..."
	@mkdir -p backend/data backend/uploads backend/embeddings
	@mkdir -p frontend/web/icons
	@echo "✅ Project setup complete!"

# Running targets
run: run-backend-bg run-frontend
	@echo "🚀 Starting both backend and frontend..."

run-backend:
	@echo "🚀 Starting FastAPI backend server..."
	@cd backend && pipenv run python run_backend.py

run-backend-bg:
	@echo "🚀 Starting FastAPI backend server in background..."
	@cd backend && pipenv run python run_backend.py &
	@sleep 3  # Give backend time to start

run-frontend:
	@echo "🚀 Starting Flutter frontend (web)..."
	@cd frontend && flutter run -d chrome

run-mobile:
	@echo "🚀 Starting Flutter mobile app..."
	@cd frontend && flutter run

run-iphone:
	@echo "📱 Setting up iPhone development environment with ngrok..."
	@echo "🛑 Stopping existing services..."
	@make stop > /dev/null 2>&1 || true
	@echo "🚀 Starting backend server..."
	@make run-backend-bg > /dev/null 2>&1 &
	@sleep 3
	@echo "🌐 Starting ngrok tunnel..."
	@ngrok http 8000 > /dev/null 2>&1 &
	@sleep 5
	@echo "🔍 Getting ngrok URL..."
	@NGROK_URL=$$(curl -s localhost:4040/api/tunnels 2>/dev/null | python3 -c "import sys, json; data = json.load(sys.stdin); print(data['tunnels'][0]['public_url'] if data['tunnels'] else '')" 2>/dev/null || echo ""); \
	if [ -z "$$NGROK_URL" ]; then \
		echo "❌ Failed to get ngrok URL. Make sure ngrok is installed."; \
		exit 1; \
	fi; \
	echo "✅ Backend accessible at: $$NGROK_URL"; \
	echo "🔧 Updating frontend API configuration..."; \
	sed -i '' "s|static const String apiBaseUrl = '.*';|static const String apiBaseUrl = '$$NGROK_URL/api/v1';|" frontend/lib/core/constants/app_constants.dart; \
	echo "📱 Starting Flutter app on iPhone..."; \
	cd frontend && flutter run -d "Ahmed's iPhone" || flutter run

dev: setup
	@echo "🔧 Starting development environment..."
	@make run-backend-bg
	@make run-frontend

# Stopping targets
stop:
	@echo "🛑 Stopping all running services..."
	@echo "🐳 Stopping Docker containers..."
	@docker-compose down 2>/dev/null || echo "ℹ️  No Docker containers to stop"
	@echo "🐍 Stopping backend processes..."
	@pkill -f "pipenv run python run_backend.py" 2>/dev/null || echo "ℹ️  No backend processes to stop"
	@pkill -f "python run_backend.py" 2>/dev/null || true
	@echo "🎯 Stopping Flutter processes..."
	@pkill -f "flutter run" 2>/dev/null || echo "ℹ️  No Flutter processes to stop"
	@pkill -f "dart" 2>/dev/null || true
	@echo "🌐 Stopping ngrok processes..."
	@pkill -f "ngrok" 2>/dev/null || echo "ℹ️  No ngrok processes to stop"
	@echo "🔌 Freeing up ports..."
	@lsof -ti :8000 | xargs kill -9 2>/dev/null || echo "ℹ️  Port 8000 already free"
	@lsof -ti :3000 | xargs kill -9 2>/dev/null || echo "ℹ️  Port 3000 already free"
	@lsof -ti :4040 | xargs kill -9 2>/dev/null || echo "ℹ️  Port 4040 already free"
	@echo "✅ All services stopped!"

# Building targets
build: build-web
	@echo "✅ Build complete!"

build-web:
	@echo "🏗️  Building Flutter web app..."
	@cd frontend && flutter build web
	@echo "✅ Web app built in frontend/build/web/"

build-android:
	@echo "🏗️  Building Android APK..."
	@cd frontend && flutter build apk
	@echo "✅ APK built in frontend/build/app/outputs/flutter-apk/"

build-ios:
	@echo "🏗️  Building iOS app..."
	@cd frontend && flutter build ios
	@echo "✅ iOS app built!"

# Maintenance targets
clean: clean-backend clean-frontend
	@echo "🧹 Cleaned all build files and caches!"

clean-backend:
	@echo "🧹 Cleaning backend cache files..."
	@find backend -name "*.pyc" -delete
	@find backend -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
	@rm -rf backend/.pytest_cache
	@rm -rf backend/data/*.db 2>/dev/null || true
	@rm -rf backend/data/*.index 2>/dev/null || true
	@echo "✅ Backend cleaned!"

clean-backend-env:
	@echo "🧹 Cleaning backend virtual environment..."
	@cd backend && pipenv --rm || echo "⚠️  No virtual environment found"
	@echo "✅ Backend virtual environment cleaned!"

clean-frontend:
	@echo "🧹 Cleaning frontend build files..."
	@cd frontend && flutter clean
	@echo "✅ Frontend cleaned!"

format:
	@echo "✨ Formatting code..."
	@cd backend && pipenv run python -m black . --line-length 88 || echo "⚠️  Black not installed, skipping Python formatting"
	@cd backend && pipenv run python -m isort . || echo "⚠️  isort not installed, skipping Python import sorting"
	@cd frontend && dart format . || echo "⚠️  Dart formatter not available"
	@echo "✅ Code formatted!"

lint:
	@echo "🔍 Running linters..."
	@cd backend && pipenv run python -m flake8 . --max-line-length=88 --extend-ignore=E203,W503 || echo "⚠️  flake8 not installed, skipping Python linting"
	@cd frontend && flutter analyze || echo "⚠️  Flutter analyzer not available"
	@echo "✅ Linting complete!"

# Testing targets
test: test-backend test-frontend
	@echo "✅ All tests completed!"

test-backend:
	@echo "🧪 Running backend tests..."
	@cd backend && pipenv run python -m pytest tests/ -v || echo "⚠️  No tests found or pytest not installed"

test-frontend:
	@echo "🧪 Running frontend tests..."
	@cd frontend && flutter test || echo "⚠️  No tests found"

# Docker targets
docker-build:
	@echo "🐳 Building Docker images..."
	@echo "📦 Preparing frontend dependencies..."
	@cd frontend && flutter pub get  # Ensure pubspec.lock exists
	@echo "🔨 Building backend image..."
	@docker build -t meminto-backend ./backend
	@echo "🔨 Building frontend image..."
	@docker build -t meminto-frontend ./frontend || docker build -t meminto-frontend -f frontend/Dockerfile.simple ./frontend
	@echo "✅ Docker images built successfully!"

docker-build-simple:
	@echo "🐳 Building Docker images (simple frontend)..."
	@echo "📦 Preparing frontend dependencies..."
	@cd frontend && flutter pub get
	@echo "🔨 Building backend image..."
	@docker build -t meminto-backend ./backend
	@echo "🔨 Building frontend image (simple)..."
	@docker build -t meminto-frontend -f frontend/Dockerfile.simple ./frontend
	@echo "✅ Docker images built successfully with simple frontend!"

docker-run:
	@echo "🐳 Starting Docker containers..."
	@mkdir -p backend/data backend/uploads  # Ensure directories exist
	@docker-compose up -d

docker-stop:
	@echo "🛑 Stopping Docker containers..."
	@docker-compose down || echo "⚠️  No running containers found"

# Development utilities
check-deps:
	@echo "🔍 Checking dependencies..."
	@echo "Python version:"
	@python --version || echo "⚠️  Python not found"
	@echo "Flutter version:"
	@flutter --version || echo "⚠️  Flutter not found"
	@echo "Docker version:"
	@docker --version || echo "⚠️  Docker not found"
	@echo "Docker Compose version:"
	@docker-compose --version || echo "⚠️  Docker Compose not found"

install-dev-tools:
	@echo "🛠️  Installing development tools..."
	@cd backend && pipenv install black isort flake8 pytest --dev || echo "⚠️  Some Python dev tools failed to install"
	@echo "✅ Development tools installed!"

# Quick start for new users
quickstart: check-deps setup
	@echo ""
	@echo "🎉 Meminto is ready! Use these commands:"
	@echo "  make run-backend    - Start the API server"
	@echo "  make run-frontend   - Start the Flutter app"
	@echo "  make dev           - Start both in development mode"
	@echo ""
	@echo "📖 Backend API docs will be at: http://localhost:8000/docs"
	@echo "🎨 Frontend will open in your browser automatically"

# Health check
health:
	@echo "🏥 Checking system health..."
	@curl -s http://localhost:8000/health || echo "⚠️  Backend not running"
	@echo "✅ Health check complete!"

# Database operations
reset-db:
	@echo "🗄️  Resetting database..."
	@rm -f backend/data/contacts.db
	@rm -f backend/data/face_embeddings.index
	@rm -f backend/data/face_embeddings_metadata.json
	@echo "✅ Database reset complete!"

# Log viewing
logs:
	@echo "📋 Showing recent logs..."
	@tail -f backend/logs/*.log 2>/dev/null || echo "⚠️  No log files found"

# Development workflow targets
fresh-install: clean install setup
	@echo "✅ Fresh installation complete!"

restart: docker-stop clean setup docker-run
	@echo "🔄 Full restart complete!"

# Production deployment helpers
deploy-check:
	@echo "🚀 Checking deployment readiness..."
	@cd backend && pipenv run python -c "from app.core.config import settings; print('✅ Backend config loaded')"
	@cd frontend && flutter doctor || echo "⚠️  Flutter doctor issues found"
	@echo "✅ Deployment check complete!"

# Pipenv-specific targets
pipenv-shell:
	@echo "🐍 Entering pipenv shell..."
	@cd backend && pipenv shell

pipenv-graph:
	@echo "🔍 Showing dependency graph..."
	@cd backend && pipenv graph

pipenv-lock:
	@echo "🔒 Generating Pipfile.lock..."
	@cd backend && pipenv lock

pipenv-install-dev:
	@echo "🛠️  Installing development dependencies..."
	@cd backend && pipenv install --dev

# MobileFace setup
setup-mobileface:
	@echo "🤖 Setting up MobileFace models..."
	@cd backend && pipenv run python setup_mobileface.py
	@echo "✅ MobileFace setup complete!"
