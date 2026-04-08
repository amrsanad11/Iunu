// core/utils/upload_utils.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class UploadUtils {
  static Future<String> uploadImage({
    required File imageFile,
    required String uploadUrl,
    required Map<String, String> fields,
    String fileFieldName = 'avatar',
    String? oldImageUrl,
    Function(double progress)? onProgress,
    int maxWidth = 1920,
    int quality = 85, // أحسن قيمة للتوازن
  }) async {
    try {
      // ضغط الصورة
      File compressedFile = await _compressImage(
        imageFile,
        maxWidth: maxWidth,
        quality: quality,
      );

      // إعداد الطلب
      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));
      request.fields.addAll(fields);
      if (oldImageUrl != null && oldImageUrl.isNotEmpty) {
        request.fields['old_image_url'] = oldImageUrl;
      }

      request.files.add(await http.MultipartFile.fromPath(
        fileFieldName,
        compressedFile.path,
        filename: path.basename(compressedFile.path),
      ));

      // إرسال مع تتبع التقدم
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      // Progress (اختياري)
      if (onProgress != null) {
        onProgress(1.0);
      }

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          String? url = data['data']?['avatar_url'] ?? 
                        data['data']?['image_url'] ?? 
                        data['url'] ?? 
                        data['image'];
          if (url == null) throw Exception("No URL returned");
          return url.toString();
        } else {
          throw Exception(data['message'] ?? "Upload failed");
        }
      } else {
        throw Exception("Server error: ${response.statusCode}");
      }
    } catch (e) {
      rethrow;
    }
  }

  // الدالة المضغوطة (JPEG فقط - بدون أي package إضافي)
  static Future<File> _compressImage(
    File file, {
    int maxWidth = 1920,
    int quality = 85,
  }) async {
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) throw Exception("Invalid image file");

    if (image.width > maxWidth) {
      image = img.copyResize(image, width: maxWidth);
    }

    final jpgBytes = img.encodeJpg(image, quality: quality);

    final tempDir = await getTemporaryDirectory();
    final fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final compressedFile = File('${tempDir.path}/$fileName');
    await compressedFile.writeAsBytes(jpgBytes);

    return compressedFile;
  }

  /// Delete old image from server (optional helper)
  static Future<void> deleteOldImage(String imageUrl) async {
    // You can make a separate API or send with upload
    // Example: call delete_image.php?path=uploads/xxx.jpg
  }
}
