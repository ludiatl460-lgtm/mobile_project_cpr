import 'dart:typed_data';
import 'package:dio/dio.dart';

class CloudinaryService {
  static const _definedCloudName = String.fromEnvironment(
    'CLOUDINARY_CLOUD_NAME',
  );
  static const _definedUploadPreset = String.fromEnvironment(
    'CLOUDINARY_UPLOAD_PRESET',
  );

  static final String _cloudName = _definedCloudName.isEmpty
      ? 'g8cjkrtc'
      : _definedCloudName;
  static final String _uploadPreset = _definedUploadPreset.isEmpty
      ? 'kenglee'
      : _definedUploadPreset;

  static Future<String> uploadBytes(Uint8List bytes, String fileName) async {
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      'upload_preset': _uploadPreset,
      'folder': 'heroman/customer',
    });

    final response = await Dio().post(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
      data: formData,
    );

    final url = response.data['secure_url']?.toString();
    if (url == null || url.isEmpty) {
      throw Exception('Cloudinary ບໍ່ສົ່ງ URL ກັບຄືນ');
    }
    return url;
  }
}
