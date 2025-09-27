import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import '../models/contact.dart';
import '../models/face_detection.dart';

class ApiService {
  final String baseUrl;
  final http.Client _client;

  ApiService({required this.baseUrl}) : _client = http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Face Detection and Recognition
  Future<ProcessImageResponse> detectFaces(String base64Image) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/faces/detect'),
        headers: _headers,
        body: jsonEncode({
          'image_data': base64Image,
          'detect_only': true,
        }),
      );

      if (response.statusCode == 200) {
        return ProcessImageResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ApiException('Failed to detect faces: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error during face detection: $e');
    }
  }

  Future<ProcessImageResponse> recognizeFaces(String base64Image) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/faces/recognize'),
        headers: _headers,
        body: jsonEncode({
          'image_data': base64Image,
          'detect_only': false,
        }),
      );

      if (response.statusCode == 200) {
        return ProcessImageResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ApiException('Failed to recognize faces: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error during face recognition: $e');
    }
  }

  Future<RegisterFaceResponse> registerFace({
    required String base64Image,
    required Contact contactInfo,
    List<int>? faceBoundingBox,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/faces/register'),
        headers: _headers,
        body: jsonEncode({
          'image_data': base64Image,
          'contact_info': contactInfo.toJson(),
          if (faceBoundingBox != null) 'face_bounding_box': faceBoundingBox,
        }),
      );

      if (response.statusCode == 200) {
        return RegisterFaceResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ApiException('Failed to register face: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error during face registration: $e');
    }
  }

  Future<ProcessImageResponse> uploadAndRecognize(Uint8List imageBytes) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/faces/upload'),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: 'image.jpg',
        ),
      );

      final streamedResponse = await _client.send(request);
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        return ProcessImageResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ApiException('Failed to upload and recognize: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error during upload: $e');
    }
  }

  // Contact Management
  Future<ContactListResponse> getContacts({
    int skip = 0,
    int limit = 100,
    String? search,
  }) async {
    try {
      final queryParams = {
        'skip': skip.toString(),
        'limit': limit.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final uri = Uri.parse('$baseUrl/contacts/').replace(
        queryParameters: queryParams,
      );

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        return ContactListResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ApiException('Failed to get contacts: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error getting contacts: $e');
    }
  }

  Future<Contact> getContact(String contactId) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/contacts/$contactId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return Contact.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw ApiException('Contact not found');
      } else {
        throw ApiException('Failed to get contact: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error getting contact: $e');
    }
  }

  Future<Contact> createContact(Contact contact) async {
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/contacts/'),
        headers: _headers,
        body: jsonEncode(contact.toJson()),
      );

      if (response.statusCode == 200) {
        return Contact.fromJson(jsonDecode(response.body));
      } else {
        throw ApiException('Failed to create contact: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error creating contact: $e');
    }
  }

  Future<Contact> updateContact(String contactId, Map<String, dynamic> updateData) async {
    try {
      final response = await _client.put(
        Uri.parse('$baseUrl/contacts/$contactId'),
        headers: _headers,
        body: jsonEncode(updateData),
      );

      if (response.statusCode == 200) {
        return Contact.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 404) {
        throw ApiException('Contact not found');
      } else {
        throw ApiException('Failed to update contact: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error updating contact: $e');
    }
  }

  Future<bool> deleteContact(String contactId) async {
    try {
      final response = await _client.delete(
        Uri.parse('$baseUrl/contacts/$contactId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return true;
      } else if (response.statusCode == 404) {
        throw ApiException('Contact not found');
      } else {
        throw ApiException('Failed to delete contact: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error deleting contact: $e');
    }
  }

  Future<List<Contact>> searchContactsByName(String name, {int limit = 10}) async {
    try {
      final uri = Uri.parse('$baseUrl/contacts/search/$name').replace(
        queryParameters: {'limit': limit.toString()},
      );

      final response = await _client.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final List<dynamic> contactsJson = jsonDecode(response.body);
        return contactsJson.map((json) => Contact.fromJson(json)).toList();
      } else {
        throw ApiException('Failed to search contacts: ${response.statusCode}');
      }
    } catch (e) {
      throw ApiException('Network error searching contacts: $e');
    }
  }

  // Health Check
  Future<bool> checkHealth() async {
    try {
      final response = await _client.get(
        Uri.parse('${baseUrl.replaceAll('/api/v1', '')}/health'),
        headers: _headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  void dispose() {
    _client.close();
  }
}

class ContactListResponse {
  final List<Contact> contacts;
  final int totalCount;

  ContactListResponse({
    required this.contacts,
    required this.totalCount,
  });

  factory ContactListResponse.fromJson(Map<String, dynamic> json) {
    return ContactListResponse(
      contacts: (json['contacts'] as List)
          .map((contact) => Contact.fromJson(contact))
          .toList(),
      totalCount: json['total_count'] ?? 0,
    );
  }
}

class RegisterFaceResponse {
  final bool success;
  final String contactId;
  final String faceId;
  final String message;

  RegisterFaceResponse({
    required this.success,
    required this.contactId,
    required this.faceId,
    required this.message,
  });

  factory RegisterFaceResponse.fromJson(Map<String, dynamic> json) {
    return RegisterFaceResponse(
      success: json['success'] ?? false,
      contactId: json['contact_id'] ?? '',
      faceId: json['face_id'] ?? '',
      message: json['message'] ?? '',
    );
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}
