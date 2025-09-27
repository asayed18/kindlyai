import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../providers/face_detection_provider.dart';
import '../models/face_detection.dart';
import '../widgets/face_overlay_widget.dart';
import '../widgets/contact_card_widget.dart';
import '../screens/contact_form_screen.dart';
import '../core/constants/app_constants.dart';

class FaceDetectionScreen extends StatefulWidget {
  const FaceDetectionScreen({super.key});

  @override
  State<FaceDetectionScreen> createState() => _FaceDetectionScreenState();
}

class _FaceDetectionScreenState extends State<FaceDetectionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Face Detection'),
        actions: [
          Consumer<FaceDetectionProvider>(
            builder: (context, provider, child) {
              if (provider.hasResults) {
                return IconButton(
                  onPressed: provider.clearResults,
                  icon: const Icon(Icons.clear_all),
                  tooltip: 'Clear Results',
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<FaceDetectionProvider>(
        builder: (context, faceProvider, child) {
          return Column(
            children: [
            // Image Selection Section
            if (!faceProvider.hasImage)
              _buildImageSelectionSection(context, faceProvider)
            else
              _buildImageDisplaySection(context, faceProvider),

            // Action Buttons
            if (faceProvider.hasImage && !faceProvider.isLoading)
              _buildActionButtons(context, faceProvider),

              // Loading Indicator
              if (faceProvider.isLoading)
                _buildLoadingSection(context, faceProvider),

              // Results Section
              if (faceProvider.hasResults)
                Expanded(
                  child: _buildResultsSection(context, faceProvider),
                ),

              // Error Section
              if (faceProvider.state == FaceDetectionState.error)
                _buildErrorSection(context, faceProvider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImageSelectionSection(BuildContext context, FaceDetectionProvider provider) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image,
              size: 80,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              'Select an image to detect faces',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: provider.pickImageFromCamera,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
                ElevatedButton.icon(
                  onPressed: provider.pickImageFromGallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageDisplaySection(BuildContext context, FaceDetectionProvider provider) {
    return Card(
      margin: const EdgeInsets.all(AppConstants.padding),
      child: Column(
        children: [
          Container(
            height: 300,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: MemoryImage(provider.currentImageBytes!),
                fit: BoxFit.contain,
              ),
            ),
            child: provider.hasResults 
                ? _buildFaceOverlay(provider)
                : null,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton.icon(
                onPressed: provider.pickImageFromCamera,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Retake'),
              ),
              TextButton.icon(
                onPressed: provider.pickImageFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Choose Another'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFaceOverlay(FaceDetectionProvider provider) {
    return FutureBuilder<ui.Image>(
      future: _getImageFromBytes(provider.currentImageBytes!),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Container();
        
        final originalImage = snapshot.data!;
        return FaceOverlayWidget(
          faces: provider.lastResult!.faces,
          imageSize: Size(originalImage.width.toDouble(), originalImage.height.toDouble()),
        );
      },
    );
  }

  Future<ui.Image> _getImageFromBytes(Uint8List bytes) async {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(bytes, (ui.Image img) {
      completer.complete(img);
    });
    return completer.future;
  }

  Widget _buildActionButtons(BuildContext context, FaceDetectionProvider provider) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.padding),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: provider.detectFaces,
              icon: const Icon(Icons.search),
              label: const Text('Detect Faces'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: provider.recognizeFaces,
              icon: const Icon(Icons.face),
              label: const Text('Recognize'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSection(BuildContext context, FaceDetectionProvider provider) {
    String loadingText;
    switch (provider.state) {
      case FaceDetectionState.detecting:
        loadingText = 'Detecting faces...';
        break;
      case FaceDetectionState.recognizing:
        loadingText = 'Recognizing faces...';
        break;
      case FaceDetectionState.registering:
        loadingText = 'Registering face...';
        break;
      default:
        loadingText = 'Processing...';
    }

    return Padding(
      padding: const EdgeInsets.all(AppConstants.padding),
      child: Column(
        children: [
          LoadingAnimationWidget.staggeredDotsWave(
            color: Theme.of(context).colorScheme.primary,
            size: 40,
          ),
          const SizedBox(height: 16),
          Text(
            loadingText,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection(BuildContext context, FaceDetectionProvider provider) {
    final result = provider.lastResult!;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Results Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detection Results',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Faces: ${result.faces.length}'),
                          Text('Known: ${provider.knownFaces.length}'),
                          Text('Unknown: ${provider.unknownFaces.length}'),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Processing Time:',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '${result.processingTime.toStringAsFixed(2)}s',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Known Faces Section
          if (provider.hasKnownFaces) ...[
            Text(
              'Known Faces',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 8),
            ...provider.knownFaces.map((face) => ContactCard(
              faceResult: face,
              onEdit: () => _navigateToEditContact(context, face.contact!),
            )),
            const SizedBox(height: 16),
          ],

          // Unknown Faces Section
          if (provider.hasUnknownFaces) ...[
            Text(
              'Unknown Faces',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 8),
            ...provider.unknownFaces.asMap().entries.map((entry) {
              final index = entry.key + 1;
              final face = entry.value;
              return _UnknownFaceCard(
                faceResult: face,
                unknownIndex: index,
                onRegister: () => _navigateToRegisterFace(context, face),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorSection(BuildContext context, FaceDetectionProvider provider) {
    return Container(
      margin: const EdgeInsets.all(AppConstants.padding),
      padding: const EdgeInsets.all(AppConstants.padding),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Error',
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  provider.errorMessage ?? 'Unknown error occurred',
                  style: TextStyle(color: Colors.red.shade600),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: provider.clearError,
            child: const Text('Dismiss'),
          ),
        ],
      ),
    );
  }

  void _navigateToEditContact(BuildContext context, contact) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContactFormScreen(
          contact: contact,
          mode: ContactFormMode.edit,
        ),
      ),
    );
  }

  void _navigateToRegisterFace(BuildContext context, FaceRecognitionResult face) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContactFormScreen(
          mode: ContactFormMode.registerFace,
          faceToRegister: face,
        ),
      ),
    );
  }
}

class _UnknownFaceCard extends StatelessWidget {
  final FaceRecognitionResult faceResult;
  final int unknownIndex;
  final VoidCallback onRegister;

  const _UnknownFaceCard({
    required this.faceResult,
    required this.unknownIndex,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.padding),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.person_outline,
                size: 32,
                color: Colors.grey,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Unknown Person $unknownIndex',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Confidence: ${(faceResult.detection.confidence * 100).toStringAsFixed(1)}%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: onRegister,
              icon: const Icon(Icons.person_add),
              label: const Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}
