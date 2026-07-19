import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryService {
  final Dio _dio = Dio();
  final String cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  final String apiKey = dotenv.env['CLOUDINARY_API_KEY'] ?? '';
  final String apiSecret = dotenv.env['CLOUDINARY_API_SECRET'] ?? '';

  bool get isConfigured =>
      cloudName.isNotEmpty && apiKey.isNotEmpty && apiSecret.isNotEmpty;

  /// Uploads an image file (bytes or file path) to Cloudinary.
  /// Returns the secure URL of the uploaded image.
  Future<String> uploadImage(
      List<int> imageBytes,
      String fileName, {
        String? folder,
        Map<String, String>? customParams,
      }) async {
    if (!isConfigured) {
      throw Exception('Cloudinary is not configured.');
    }

    final url = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

    // Build form data
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(
        imageBytes,
        filename: fileName,
      ),
      'api_key': apiKey,
      'timestamp': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      // We'll add signature later; for simplicity we use unsigned upload if allowed.
      // Alternatively, you can generate a signature on the server.
    });

    // Add optional parameters
    if (folder != null) {
      formData.fields.add(MapEntry('folder', folder));
    }
    if (customParams != null) {
      customParams.forEach((key, value) {
        formData.fields.add(MapEntry(key, value));
      });
    }

    try {
      final response = await _dio.post(
        url,
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
        ),
      );
      if (response.statusCode == 200) {
        return response.data['secure_url'] as String;
      } else {
        throw Exception('Cloudinary upload failed: ${response.data}');
      }
    } on DioException catch (e) {
      throw Exception('Cloudinary upload error: ${e.message}');
    }
  }
}