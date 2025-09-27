import 'contact.dart';

class FaceDetection {
  final String faceId;
  final BoundingBox boundingBox;
  final double confidence;
  final List<double>? embedding;

  FaceDetection({
    required this.faceId,
    required this.boundingBox,
    required this.confidence,
    this.embedding,
  });

  factory FaceDetection.fromJson(Map<String, dynamic> json) {
    return FaceDetection(
      faceId: json['face_id'] ?? '',
      boundingBox: BoundingBox.fromJson(json['bounding_box']),
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      embedding: json['embedding']?.cast<double>(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'face_id': faceId,
      'bounding_box': boundingBox.toJson(),
      'confidence': confidence,
      'embedding': embedding,
    };
  }
}

class BoundingBox {
  final int top;
  final int right;
  final int bottom;
  final int left;

  BoundingBox({
    required this.top,
    required this.right,
    required this.bottom,
    required this.left,
  });

  factory BoundingBox.fromJson(List<dynamic> json) {
    return BoundingBox(
      top: json[0],
      right: json[1],
      bottom: json[2],
      left: json[3],
    );
  }

  List<int> toJson() {
    return [top, right, bottom, left];
  }

  double get width => (right - left).toDouble();
  double get height => (bottom - top).toDouble();
}

class FaceRecognitionResult {
  final FaceDetection detection;
  final Contact? contact;
  final double matchConfidence;

  FaceRecognitionResult({
    required this.detection,
    this.contact,
    required this.matchConfidence,
  });

  factory FaceRecognitionResult.fromJson(Map<String, dynamic> json) {
    return FaceRecognitionResult(
      detection: FaceDetection.fromJson(json['detection']),
      contact: json['contact'] != null ? Contact.fromJson(json['contact']) : null,
      matchConfidence: (json['match_confidence'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'detection': detection.toJson(),
      'contact': contact?.toJson(),
      'match_confidence': matchConfidence,
    };
  }

  bool get isKnownPerson => contact != null && matchConfidence > 0.85;
  bool get isUnknownPerson => contact == null || matchConfidence <= 0.85;
}

class ProcessImageResponse {
  final List<FaceRecognitionResult> faces;
  final double processingTime;

  ProcessImageResponse({
    required this.faces,
    required this.processingTime,
  });

  factory ProcessImageResponse.fromJson(Map<String, dynamic> json) {
    return ProcessImageResponse(
      faces: (json['faces'] as List)
          .map((face) => FaceRecognitionResult.fromJson(face))
          .toList(),
      processingTime: (json['processing_time'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'faces': faces.map((face) => face.toJson()).toList(),
      'processing_time': processingTime,
    };
  }
}
