import 'package:image_picker/image_picker.dart';
import 'dart:convert';

/// Spark-compatible image persistence.
///
/// Cloud Storage requires the Blaze plan for new Firebase projects. Small,
/// compressed images are therefore stored as data URLs in Firestore.
class StorageService {
  static const int _authorMaxBytes = 450 * 1024;
  static const int _pieceMaxBytes = 140 * 1024;

  Future<String> uploadImage(XFile file, String folder) async {
    final bytes = await file.readAsBytes();
    final maxBytes = folder == 'author' ? _authorMaxBytes : _pieceMaxBytes;
    if (bytes.length > maxBytes) {
      final maxKb = maxBytes ~/ 1024;
      throw StateError(
        'Image trop lourde (${bytes.length ~/ 1024} Ko). '
        'Choisissez une image de moins de $maxKb Ko.',
      );
    }
    return 'data:${_mimeType(file.name)};base64,${base64Encode(bytes)}';
  }

  String _mimeType(String name) {
    switch (name.split('.').last.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}
