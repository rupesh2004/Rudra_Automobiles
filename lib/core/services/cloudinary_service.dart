import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryService {
  final Dio _dio = Dio();
  final String cloudName = dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  final String uploadPreset = dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';

  bool get isConfigured => cloudName.isNotEmpty && uploadPreset.isNotEmpty;

  Future<String> uploadImage(
    List<int> imageBytes,
    String fileName, {
    String? folder,
  }) async {
    if (!isConfigured) {
      throw Exception('Cloudinary is not configured (missing cloud_name or upload_preset).');
    }

    final url = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(imageBytes, filename: fileName),
      'upload_preset': uploadPreset,
      if (folder != null) 'folder': folder,
    });

    try {
      print('📤 Uploading to Cloudinary: $fileName');
      final response = await _dio.post(
        url,
        data: formData,
        options: Options(
          headers: {'Content-Type': 'multipart/form-data'},
          validateStatus: (_) => true,
        ),
      );

      if (response.statusCode == 200) {
        final url = response.data['secure_url'] as String;
        print('✅ Uploaded: $url');
        return url;
      } else {
        print('❌ Upload failed (${response.statusCode}): ${response.data}');
        throw Exception('Cloudinary upload failed: ${response.data}');
      }
    } on DioException catch (e) {
      print('❌ Dio error: ${e.message}');
      throw Exception('Cloudinary upload error: ${e.message}');
    } catch (e) {
      print('❌ Unexpected error: $e');
      rethrow;
    }
  }
}