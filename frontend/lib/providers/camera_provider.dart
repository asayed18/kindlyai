import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

enum CameraState {
  notInitialized,
  initializing,
  ready,
  takingPicture,
  error,
}

class CameraProvider with ChangeNotifier {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  CameraState _state = CameraState.notInitialized;
  String? _errorMessage;
  int _selectedCameraIndex = 0;
  bool _isFlashOn = false;

  // Getters
  CameraController? get controller => _controller;
  List<CameraDescription> get cameras => _cameras;
  CameraState get state => _state;
  String? get errorMessage => _errorMessage;
  int get selectedCameraIndex => _selectedCameraIndex;
  bool get isFlashOn => _isFlashOn;
  bool get isInitialized => _controller?.value.isInitialized ?? false;
  bool get canTakePicture => _state == CameraState.ready && isInitialized;
  bool get hasMultipleCameras => _cameras.length > 1;

  void _setState(CameraState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(CameraState.error);
  }

  void clearError() {
    _errorMessage = null;
    if (_state == CameraState.error) {
      _setState(_controller?.value.isInitialized == true 
          ? CameraState.ready 
          : CameraState.notInitialized);
    }
  }

  // Initialize Camera
  Future<void> initializeCamera() async {
    try {
      _setState(CameraState.initializing);
      
      // Get available cameras
      _cameras = await availableCameras();
      
      if (_cameras.isEmpty) {
        _setError('No cameras available on this device');
        return;
      }
      
      // Initialize with first camera (usually back camera)
      await _initializeCameraController(_selectedCameraIndex);
      
    } catch (e) {
      _setError('Failed to initialize camera: $e');
    }
  }

  Future<void> _initializeCameraController(int cameraIndex) async {
    if (cameraIndex >= _cameras.length) {
      _setError('Invalid camera index');
      return;
    }

    try {
      // Dispose previous controller
      await _controller?.dispose();
      
      // Create new controller
      _controller = CameraController(
        _cameras[cameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid 
            ? ImageFormatGroup.nv21 
            : ImageFormatGroup.bgra8888,
      );
      
      // Initialize controller
      await _controller!.initialize();
      
      _selectedCameraIndex = cameraIndex;
      _setState(CameraState.ready);
      
    } catch (e) {
      _setError('Failed to initialize camera controller: $e');
    }
  }

  // Switch Camera
  Future<void> switchCamera() async {
    if (!hasMultipleCameras) return;
    
    try {
      final nextIndex = (_selectedCameraIndex + 1) % _cameras.length;
      await _initializeCameraController(nextIndex);
    } catch (e) {
      _setError('Failed to switch camera: $e');
    }
  }

  // Toggle Flash
  Future<void> toggleFlash() async {
    if (_controller == null || !isInitialized) return;
    
    try {
      _isFlashOn = !_isFlashOn;
      await _controller!.setFlashMode(
        _isFlashOn ? FlashMode.always : FlashMode.off
      );
      notifyListeners();
    } catch (e) {
      _setError('Failed to toggle flash: $e');
    }
  }

  // Take Picture
  Future<Uint8List?> takePicture() async {
    if (!canTakePicture) {
      _setError('Camera not ready to take picture');
      return null;
    }

    try {
      _setState(CameraState.takingPicture);
      
      final XFile image = await _controller!.takePicture();
      final Uint8List imageBytes = await image.readAsBytes();
      
      _setState(CameraState.ready);
      return imageBytes;
      
    } catch (e) {
      _setError('Failed to take picture: $e');
      return null;
    }
  }

  // Start Video Recording (for future use)
  Future<void> startVideoRecording() async {
    if (!canTakePicture) return;
    
    try {
      await _controller!.startVideoRecording();
      notifyListeners();
    } catch (e) {
      _setError('Failed to start video recording: $e');
    }
  }

  // Stop Video Recording (for future use)
  Future<XFile?> stopVideoRecording() async {
    if (_controller == null || !_controller!.value.isRecordingVideo) {
      return null;
    }
    
    try {
      final XFile video = await _controller!.stopVideoRecording();
      notifyListeners();
      return video;
    } catch (e) {
      _setError('Failed to stop video recording: $e');
      return null;
    }
  }

  // Set Zoom Level
  Future<void> setZoomLevel(double zoomLevel) async {
    if (_controller == null || !isInitialized) return;
    
    try {
      final double minZoom = await _controller!.getMinZoomLevel();
      final double maxZoom = await _controller!.getMaxZoomLevel();
      final double clampedZoom = zoomLevel.clamp(minZoom, maxZoom);
      
      await _controller!.setZoomLevel(clampedZoom);
      notifyListeners();
    } catch (e) {
      _setError('Failed to set zoom level: $e');
    }
  }

  // Get Camera Info
  String get cameraDescription {
    if (_selectedCameraIndex >= _cameras.length) return 'Unknown';
    return _cameras[_selectedCameraIndex].name;
  }

  CameraLensDirection get currentLensDirection {
    if (_selectedCameraIndex >= _cameras.length) return CameraLensDirection.back;
    return _cameras[_selectedCameraIndex].lensDirection;
  }

  bool get isFrontCamera => currentLensDirection == CameraLensDirection.front;
  bool get isBackCamera => currentLensDirection == CameraLensDirection.back;

  // Dispose
  Future<void> disposeCamera() async {
    await _controller?.dispose();
    _controller = null;
    _setState(CameraState.notInitialized);
  }

  @override
  void dispose() {
    disposeCamera();
    super.dispose();
  }
}
