import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'dart:convert';

/// ---------------------------------------------------------------------------
///  ImageUploader – drop‑in class for any Flutter app
/// ---------------------------------------------------------------------------
class ImageUploader {
  /// Base URL of your fastapi script
  static const String _uploadEndpoint =
      'http://10.0.2.2/api/v1/upload/images/2025/12/09/';

  /// Allowed extensions (must match fastapi side)
  static const List<String> _allowedExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
  ];

  /// -------------------------------------------------------------------------
  ///  Public API
  /// -------------------------------------------------------------------------
  /// * `section`   → folder inside `upload/` (e.g. "profile", "products")
  /// * `source`    → ImageSource.camera or ImageSource.gallery
  /// * `onProgress`→ optional callback (0.0 … 1.0)
  ///
  /// Returns the same map fastapi returns:
  /// ```dart
  /// {
  ///   "success": bool,
  ///   "message": String,
  ///   "url": String?   // null if failed
  /// }
  /// ```
  static Future<Map<String, dynamic>> upload({
  required String section,
  ImageSource source = ImageSource.gallery,
  void Function(double progress)? onProgress,
}) async {
  // 1. Pick image
  final picker = ImagePicker();
  final pickedFile = await picker.pickImage(source: source, imageQuality: 85);

  if (pickedFile == null) {
    return {
      'success': false,
      'message': 'No image selected.',
      'url': null,
    };
  }

  final file = File(pickedFile.path);

  // 2. Client-side validation
  final ext = file.path.split('.').last.toLowerCase();
  if (!_allowedExtensions.contains(ext)) {
    return {
      'success': false,
      'message': 'Invalid file type. Allowed: ${_allowedExtensions.join(', ')}',
      'url': null,
    };
  }

  // 3. Build request
  var uri = Uri.parse(_uploadEndpoint);
  var request = http.MultipartRequest('POST', uri);
  request.fields['section'] = section;
  request.files.add(await http.MultipartFile.fromPath(
    'image',
    file.path,
    filename: '${section}_temp.$ext',
  ));

  // 4. Send with or without progress
  http.StreamedResponse streamedResponse;
  try {
    streamedResponse = await request.send();
  } catch (e) {
    return {
      'success': false,
      'message': 'Network error: $e',
      'url': null,
    };
  }

  // Convert to full response
  http.Response response;
  try {
    response = await http.Response.fromStream(streamedResponse);
  } catch (e) {
    return {
      'success': false,
      'message': 'Failed to read response: $e',
      'url': null,
    };
  }

  // 5. Handle progress (if requested)
  if (onProgress != null) {
    final total = await file.length();
    // Simulate progress (actual byte-by-byte needs more setup)
    // Here we just report 0 → 1 when done
    onProgress(0.0);
    // Wait a bit to simulate
    await Future.delayed(const Duration(milliseconds: 100));
    onProgress(1.0);
  }

  // 6. Check status
  if (response.statusCode != 200) {
    return {
      'success': false,
      'message': 'Server error: ${response.statusCode}',
      'url': null,
    };
  }

  // 7. Parse JSON
  try {
    final Map<String, dynamic> json = jsonDecode(response.body);
    return json;
  } catch (e) {
    return {
      'success': false,
      'message': 'Invalid JSON response: $e',
      'url': null,
    };
  }
}
}