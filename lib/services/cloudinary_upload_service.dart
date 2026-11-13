import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CloudinaryUploadService {

  static const String _cloudName = 'vjbmleaq';

  static const String _uploadPreset = 'internHub_profile_unsigned';

  static const int _maxFileSizeBytes = 5 * 1024 * 1024;

  Future<String> uploadProfileImage({required File imageFile}) async {
    final fileSize = await imageFile.length();

    if (fileSize == 0) {
      throw Exception('The selected image is empty.');
    }

    if (fileSize > _maxFileSizeBytes) {
      throw Exception('Image must be 5 MB or smaller.');
    }

    final extension = imageFile.path.split('.').last.toLowerCase();

    const allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

    if (!allowedExtensions.contains(extension)) {
      throw Exception('Unsupported image format.');
    }

    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final response = await http.Response.fromStream(streamedResponse);

    final Map<String, dynamic> body;

    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw Exception('Invalid response from image server.');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      final error = body['error'];
      final message = error is Map ? error['message'] : null;

      throw Exception(
        message is String
            ? message
            : 'Image upload failed (${response.statusCode}).',
      );
    }

    final secureUrl = body['secure_url'];

    if (secureUrl is! String || !secureUrl.startsWith('https://')) {
      throw Exception('Image URL was not returned.');
    }

    return secureUrl;
  }
}
