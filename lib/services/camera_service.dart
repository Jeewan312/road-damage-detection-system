import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class CameraService {
  static final ImagePicker _picker = ImagePicker();

  /// Opens the camera. Returns the saved photo path, or null if cancelled.
  static Future<String?> takePhoto() => _pick(ImageSource.camera);

  /// Opens the gallery (useful for testing on the emulator).
  static Future<String?> pickFromGallery() => _pick(ImageSource.gallery);

  static Future<String?> _pick(ImageSource source) async {
    final XFile? picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1920,
    );
    if (picked == null) return null;

    // Copy into the app's own folder so the photo is not lost when the
    // temporary cache is cleared.
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/reports');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }

    final destination =
        '${folder.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(picked.path).copy(destination);
    return destination;
  }
}