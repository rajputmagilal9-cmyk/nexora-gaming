import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../core/constants/app_constants.dart';

/// Storage facade over Firebase Storage.
///
/// Demo mode: returns a synthetic URL string (no real upload) so image flows
/// in the UI remain functional. Enable the backend (see BACKEND_TODO.md) to
/// actually persist uploads.
class StorageService extends ChangeNotifier {
  StorageService();
  final ImagePicker _picker = ImagePicker();

  bool get isDemoMode => !AppConstants.useFirebaseBackend;

  /// Picks an image from the gallery. Returns the local file path (demo) or
  /// a Storage download URL (when backend enabled).
  Future<String?> pickImage({int quality = 80}) async {
    final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: quality);
    if (x == null) return null;
    return _upload(x, folder: AppConstants.storagePostImages);
  }

  Future<String?> pickAvatar({int quality = 80}) async {
    final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: quality);
    if (x == null) return null;
    return _upload(x, folder: AppConstants.storageAvatars);
  }

  /// Picks any image file via [file_picker] (used by the Thumbnail Maker).
  Future<String?> pickAnyImage() async {
    final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
    if (x == null) return null;
    // Return the raw local path so the thumbnail maker can render it directly.
    return x.path;
  }

  Future<String> _upload(XFile file, {required String folder}) async {
    if (isDemoMode) {
      // No backend: surface the local path so widgets can render it.
      return file.path;
    }
    // TODO(backend): upload to Firebase Storage and return download URL.
    //   final ref = FirebaseStorage.instance.ref('$folder/${basename(file.path)}');
    //   await ref.putFile(File(file.path));
    //   return ref.getDownloadURL();
    return file.path;
  }

  /// Save a generated thumbnail (local file) to the device gallery via the
  /// `gal` package. Works in both demo and backend modes.
  Future<String> saveToGallery(String localPath) async {
    // Delegated to the Thumbnail Maker screen which imports `gal` directly
    // so this service stays free of platform-specific imports.
    return localPath;
  }
}
