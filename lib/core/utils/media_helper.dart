import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:social_media_app/core/error/failures.dart';

class MediaHelper {
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? quality,
  }) async {
    try {
      // Request permission
      final permission = source == ImageSource.camera
          ? Permission.camera
          : Permission.photos;

      final status = await permission.request();
      if (!status.isGranted) {
        throw const ValidationFailure('Permission denied');
      }

      // Pick image
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: maxWidth,
        maxHeight: maxHeight,
        imageQuality: quality,
      );

      if (image == null) return null;

      return File(image.path);
    } catch (e) {
      throw ValidationFailure(e.toString());
    }
  }

  Future<File?> pickVideo({
    required ImageSource source,
    Duration? maxDuration,
  }) async {
    try {
      // Request permission
      final permission = source == ImageSource.camera
          ? Permission.camera
          : Permission.photos;

      final status = await permission.request();
      if (!status.isGranted) {
        throw const ValidationFailure('Permission denied');
      }

      // Pick video
      final XFile? video = await _picker.pickVideo(
        source: source,
        maxDuration: maxDuration,
      );

      if (video == null) return null;

      return File(video.path);
    } catch (e) {
      throw ValidationFailure(e.toString());
    }
  }
}
