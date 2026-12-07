
import 'dart:io';

import 'package:googleapis/drive/v3.dart' as drive;
import 'package:mime/mime.dart';

class GoogleDriveStorageService {
  
  Future<String> uploadProfileImage({
    required drive.DriveApi driveApi,
    required File imageFile,
    required String userId,
  }) async {
    final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';

    final driveFile = drive.File()
      ..name =
          'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}'
          '${_extensionFor(mimeType)}'
      ..mimeType = mimeType;

    final fileLength = await imageFile.length();

    final media = drive.Media(
      imageFile.openRead(),
      fileLength,
    );

    final uploadedFile = await driveApi.files.create(
      driveFile,
      uploadMedia: media,
      $fields: 'id,name,mimeType',
    );

    final fileId = uploadedFile.id;

    if (fileId == null) {
      throw Exception('Google Drive did not return a file ID.');
    }

    return fileId;
  }

  String _extensionFor(String mimeType) {
    switch (mimeType) {
      case 'image/png':
        return '.png';
      case 'image/webp':
        return '.webp';
      case 'image/gif':
        return '.gif';
      default:
        return '.jpg';
    }
  }
}
