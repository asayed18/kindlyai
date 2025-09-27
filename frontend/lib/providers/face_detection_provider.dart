import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/face_detection.dart';
import '../models/contact.dart';
import '../services/api_service.dart';

enum FaceDetectionState {
  idle,
  detecting,
  recognizing,
  registering,
  success,
  error,
}

class FaceDetectionProvider with ChangeNotifier {
  final ApiService _apiService;
  final ImagePicker _imagePicker = ImagePicker();

  FaceDetectionProvider({required ApiService apiService}) : _apiService = apiService;

  FaceDetectionState _state = FaceDetectionState.idle;
  ProcessImageResponse? _lastResult;
  String? _errorMessage;
  Uint8List? _currentImageBytes;

  // Getters
  FaceDetectionState get state => _state;
  ProcessImageResponse? get lastResult => _lastResult;
  String? get errorMessage => _errorMessage;
  Uint8List? get currentImageBytes => _currentImageBytes;
  bool get hasImage => _currentImageBytes != null;
  bool get isLoading => _state == FaceDetectionState.detecting || 
                       _state == FaceDetectionState.recognizing || 
                       _state == FaceDetectionState.registering;
  bool get hasResults => _lastResult != null && _lastResult!.faces.isNotEmpty;

  void _setState(FaceDetectionState newState) {
    _state = newState;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _setState(FaceDetectionState.error);
  }

  void clearError() {
    _errorMessage = null;
    if (_state == FaceDetectionState.error) {
      _setState(FaceDetectionState.idle);
    }
  }

  void clearResults() {
    _lastResult = null;
    _currentImageBytes = null;
    _errorMessage = null;
    _setState(FaceDetectionState.idle);
  }

  // Image Selection
  Future<void> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        _currentImageBytes = await image.readAsBytes();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to pick image from gallery: $e');
    }
  }

  Future<void> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        _currentImageBytes = await image.readAsBytes();
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to take photo: $e');
    }
  }

  // Face Detection
  Future<void> detectFaces() async {
    if (_currentImageBytes == null) {
      _setError('No image selected');
      return;
    }

    try {
      _setState(FaceDetectionState.detecting);
      
      // Convert image to base64
      final String base64Image = base64Encode(_currentImageBytes!);
      
      // Call API
      final result = await _apiService.detectFaces(base64Image);
      
      _lastResult = result;
      _setState(FaceDetectionState.success);
    } catch (e) {
      _setError('Face detection failed: $e');
    }
  }

  // Face Recognition
  Future<void> recognizeFaces() async {
    if (_currentImageBytes == null) {
      _setError('No image selected');
      return;
    }

    try {
      _setState(FaceDetectionState.recognizing);
      
      // Convert image to base64
      final String base64Image = base64Encode(_currentImageBytes!);
      
      // Call API
      final result = await _apiService.recognizeFaces(base64Image);
      
      _lastResult = result;
      _setState(FaceDetectionState.success);
    } catch (e) {
      _setError('Face recognition failed: $e');
    }
  }

  // Upload and Recognize
  Future<void> uploadAndRecognize(Uint8List imageBytes) async {
    try {
      _setState(FaceDetectionState.recognizing);
      _currentImageBytes = imageBytes;
      
      final result = await _apiService.uploadAndRecognize(imageBytes);
      
      _lastResult = result;
      _setState(FaceDetectionState.success);
    } catch (e) {
      _setError('Upload and recognition failed: $e');
    }
  }

  // Face Registration
  Future<RegisterFaceResponse?> registerFace({
    required Contact contactInfo,
    List<int>? faceBoundingBox,
  }) async {
    if (_currentImageBytes == null) {
      _setError('No image selected');
      return null;
    }

    try {
      _setState(FaceDetectionState.registering);
      
      // Convert image to base64
      final String base64Image = base64Encode(_currentImageBytes!);
      
      // Call API
      final response = await _apiService.registerFace(
        base64Image: base64Image,
        contactInfo: contactInfo,
        faceBoundingBox: faceBoundingBox,
      );
      
      if (response.success) {
        _setState(FaceDetectionState.success);
      } else {
        _setError(response.message);
      }
      
      return response;
    } catch (e) {
      _setError('Face registration failed: $e');
      return null;
    }
  }

  // Utility methods
  List<FaceRecognitionResult> get knownFaces => 
      _lastResult?.faces.where((face) => face.isKnownPerson).toList() ?? [];
  
  List<FaceRecognitionResult> get unknownFaces => 
      _lastResult?.faces.where((face) => face.isUnknownPerson).toList() ?? [];

  bool get hasKnownFaces => knownFaces.isNotEmpty;
  bool get hasUnknownFaces => unknownFaces.isNotEmpty;

  @override
  void dispose() {
    super.dispose();
  }
}
