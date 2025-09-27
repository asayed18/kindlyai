import 'package:flutter/material.dart';

import '../models/face_detection.dart';

class FaceOverlayWidget extends StatelessWidget {
  final List<FaceRecognitionResult> faces;
  final Size imageSize;

  const FaceOverlayWidget({
    super.key,
    required this.faces,
    required this.imageSize,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: FaceOverlayPainter(faces: faces, imageSize: imageSize),
      child: Container(),
    );
  }
}

class FaceOverlayPainter extends CustomPainter {
  final List<FaceRecognitionResult> faces;
  final Size imageSize;

  FaceOverlayPainter({
    required this.faces,
    required this.imageSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    int unknownCounter = 1;
    for (final face in faces) {
      String label;
      if (face.contact != null) {
        label = face.contact!.name;
      } else {
        label = 'Unknown$unknownCounter';
        unknownCounter++;
      }
      _drawFaceBox(canvas, size, face, label);
    }
  }

  void _drawFaceBox(Canvas canvas, Size size, FaceRecognitionResult face, String label) {
    final boundingBox = face.detection.boundingBox;
    
    // Calculate scale factor for BoxFit.contain behavior
    final double scaleX = size.width / imageSize.width;
    final double scaleY = size.height / imageSize.height;
    final double scale = scaleX < scaleY ? scaleX : scaleY; // Use minimum scale to maintain aspect ratio
    
    // Calculate actual displayed image size and offset for centering
    final double displayedWidth = imageSize.width * scale;
    final double displayedHeight = imageSize.height * scale;
    final double offsetX = (size.width - displayedWidth) / 2;
    final double offsetY = (size.height - displayedHeight) / 2;
    
    // Convert bounding box coordinates to screen coordinates
    final double left = (boundingBox.left.toDouble() * scale) + offsetX;
    final double top = (boundingBox.top.toDouble() * scale) + offsetY;
    final double right = (boundingBox.right.toDouble() * scale) + offsetX;
    final double bottom = (boundingBox.bottom.toDouble() * scale) + offsetY;
    
    final rect = Rect.fromLTRB(left, top, right, bottom);
    
    // Choose color based on recognition status
    Color boxColor;
    if (face.isKnownPerson) {
      boxColor = Colors.green;
    } else if (face.isUnknownPerson) {
      boxColor = Colors.orange;
    } else {
      boxColor = Colors.blue;
    }
    
    // Draw face bounding box
    final paint = Paint()
      ..color = boxColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    
    canvas.drawRect(rect, paint);
    
    // Draw corner markers
    _drawCornerMarkers(canvas, rect, boxColor);
    
    // Draw label background and text
    _drawLabel(canvas, rect, label, boxColor);
    
    // Draw confidence indicator
    _drawConfidenceIndicator(canvas, rect, face.detection.confidence, boxColor);
  }
  
  void _drawCornerMarkers(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    
    const double markerLength = 20.0;
    
    // Top-left corner
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left + markerLength, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.left, rect.top + markerLength),
      paint,
    );
    
    // Top-right corner
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right - markerLength, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.top + markerLength),
      paint,
    );
    
    // Bottom-left corner
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left + markerLength, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left, rect.bottom - markerLength),
      paint,
    );
    
    // Bottom-right corner
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.right - markerLength, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.right, rect.bottom - markerLength),
      paint,
    );
  }
  
  void _drawLabel(Canvas canvas, Rect rect, String text, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    
    // Calculate label position (above the face box)
    final labelWidth = textPainter.width + 16;
    final labelHeight = textPainter.height + 8;
    final labelTop = rect.top - labelHeight - 4;
    final labelLeft = rect.left;
    
    final labelRect = Rect.fromLTWH(labelLeft, labelTop, labelWidth, labelHeight);
    
    // Draw label background
    final labelPaint = Paint()
      ..color = color.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(labelRect, const Radius.circular(4)),
      labelPaint,
    );
    
    // Draw text
    textPainter.paint(canvas, Offset(labelLeft + 8, labelTop + 4));
  }
  
  void _drawConfidenceIndicator(Canvas canvas, Rect rect, double confidence, Color color) {
    final indicatorWidth = 60.0;
    final indicatorHeight = 6.0;
    final indicatorTop = rect.bottom + 8;
    final indicatorLeft = rect.left;
    
    // Background
    final backgroundPaint = Paint()
      ..color = Colors.grey.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final backgroundRect = Rect.fromLTWH(
      indicatorLeft,
      indicatorTop,
      indicatorWidth,
      indicatorHeight,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(backgroundRect, const Radius.circular(3)),
      backgroundPaint,
    );
    
    // Confidence bar
    final confidencePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    final confidenceRect = Rect.fromLTWH(
      indicatorLeft,
      indicatorTop,
      indicatorWidth * confidence,
      indicatorHeight,
    );
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(confidenceRect, const Radius.circular(3)),
      confidencePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! FaceOverlayPainter || 
           oldDelegate.faces != faces ||
           oldDelegate.imageSize != imageSize;
  }
}
