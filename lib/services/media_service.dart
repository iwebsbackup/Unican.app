import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'permission_service.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();
  final PermissionService _permissions = PermissionService();

  Future<XFile?> capturePhoto() async {
    if (!Platform.isAndroid) return null;
    if (!await _permissions.requestCamera()) return null;
    return _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
      maxWidth: 1280,
      imageQuality: 80,
      requestFullMetadata: false,
    );
  }

  /// Persists a rasterised (geo-tagged) photo to app storage and returns its
  /// absolute path, or null when the bytes could not be written.
  ///
  /// The PNG from the geo-tag composer is re-encoded as JPEG (quality 85),
  /// which is roughly 5-10x smaller, so uploads finish much faster. If
  /// compression fails the original PNG is kept.
  Future<String?> saveImageBytes(
    Uint8List bytes, {
    String prefix = 'geotag',
  }) async {
    if (bytes.isEmpty) return null;
    try {
      var data = bytes;
      var ext = 'png';
      try {
        final jpg = await FlutterImageCompress.compressWithList(
          bytes,
          format: CompressFormat.jpeg,
          quality: 85,
          minWidth: 4000,
          minHeight: 4000,
        );
        if (jpg.isNotEmpty && jpg.length < bytes.length) {
          data = jpg;
          ext = 'jpg';
        }
      } catch (_) {}

      final baseDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${baseDir.path}/geo_tagged_photos');
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      final name = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(data, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }
}
