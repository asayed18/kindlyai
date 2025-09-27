import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'dart:typed_data';

import '../providers/camera_provider.dart';
import '../providers/face_detection_provider.dart';
import '../core/constants/app_constants.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CameraProvider>().initializeCamera();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          Consumer<CameraProvider>(
            builder: (context, cameraProvider, child) {
              if (cameraProvider.hasMultipleCameras) {
                return IconButton(
                  onPressed: cameraProvider.switchCamera,
                  icon: const Icon(Icons.flip_camera_android),
                  tooltip: 'Switch Camera',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      backgroundColor: Colors.black,
      body: Consumer<CameraProvider>(
        builder: (context, cameraProvider, child) {
          return Stack(
            children: [
              // Camera Preview
              _buildCameraPreview(cameraProvider),
              
              // Controls Overlay
              _buildControlsOverlay(context, cameraProvider),
              
              // Error Overlay
              if (cameraProvider.state == CameraState.error)
                _buildErrorOverlay(context, cameraProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCameraPreview(CameraProvider cameraProvider) {
    if (cameraProvider.state == CameraState.notInitialized || 
        cameraProvider.state == CameraState.initializing) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Initializing Camera...',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }

    if (cameraProvider.controller == null || !cameraProvider.isInitialized) {
      return const Center(
        child: Text(
          'Camera not available',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return Center(
      child: AspectRatio(
        aspectRatio: cameraProvider.controller!.value.aspectRatio,
        child: CameraPreview(cameraProvider.controller!),
      ),
    );
  }

  Widget _buildControlsOverlay(BuildContext context, CameraProvider cameraProvider) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.8),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Camera Info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildInfoChip(
                    context,
                    icon: Icons.camera,
                    label: cameraProvider.isFrontCamera ? 'Front' : 'Back',
                  ),
                  if (cameraProvider.isFlashOn)
                    _buildInfoChip(
                      context,
                      icon: Icons.flash_on,
                      label: 'Flash On',
                    ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Main Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Flash Toggle
                  _buildControlButton(
                    onPressed: cameraProvider.toggleFlash,
                    icon: cameraProvider.isFlashOn ? Icons.flash_on : Icons.flash_off,
                    size: 48,
                  ),
                  
                  // Capture Button
                  _buildCaptureButton(context, cameraProvider),
                  
                  // Switch Camera
                  _buildControlButton(
                    onPressed: cameraProvider.hasMultipleCameras 
                        ? cameraProvider.switchCamera 
                        : null,
                    icon: Icons.flip_camera_android,
                    size: 48,
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Instructions
              Text(
                'Position face in frame and tap to capture',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCaptureButton(BuildContext context, CameraProvider cameraProvider) {
    final isEnabled = cameraProvider.canTakePicture && 
                     cameraProvider.state != CameraState.takingPicture;
    
    return GestureDetector(
      onTap: isEnabled ? () => _takePicture(context, cameraProvider) : null,
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(
            color: isEnabled ? Colors.white : Colors.grey,
            width: 4,
          ),
        ),
        child: cameraProvider.state == CameraState.takingPicture
            ? const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: Colors.black,
                ),
              )
            : Icon(
                Icons.camera,
                size: 32,
                color: isEnabled ? Colors.black : Colors.grey,
              ),
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required IconData icon,
    double size = 56,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.black54,
        border: Border.all(color: Colors.white24),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: onPressed != null ? Colors.white : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, {
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.white70,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorOverlay(BuildContext context, CameraProvider cameraProvider) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.padding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                'Camera Error',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                cameraProvider.errorMessage ?? 'Unknown error occurred',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  cameraProvider.clearError();
                  cameraProvider.initializeCamera();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _takePicture(BuildContext context, CameraProvider cameraProvider) async {
    try {
      final imageBytes = await cameraProvider.takePicture();
      
      if (imageBytes != null && mounted) {
        // Process the image with face detection
        final faceProvider = context.read<FaceDetectionProvider>();
        await faceProvider.uploadAndRecognize(imageBytes);
        
        // Show results dialog
        _showResultsDialog(context, imageBytes, faceProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to take picture: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showResultsDialog(
    BuildContext context, 
    Uint8List imageBytes, 
    FaceDetectionProvider faceProvider
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Face Detection Results'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Thumbnail
            Container(
              width: 200,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: MemoryImage(imageBytes),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Results Summary
            if (faceProvider.hasResults) ...[
              Text('Found ${faceProvider.lastResult!.faces.length} face(s)'),
              if (faceProvider.hasKnownFaces)
                Text('Known: ${faceProvider.knownFaces.length}'),
              if (faceProvider.hasUnknownFaces)
                Text('Unknown: ${faceProvider.unknownFaces.length}'),
            ] else ...[
              const Text('No faces detected'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (faceProvider.hasResults)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Navigate to results screen or switch to detection tab
              },
              child: const Text('View Details'),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
