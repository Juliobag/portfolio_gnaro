import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:flutter/foundation.dart';
import 'dart:io';

class StorageService {
  FirebaseStorage? _storage;

  StorageService() {
    try {
      _storage = FirebaseStorage.instance;
    } catch (e) {
      debugPrint("Storage not initialized: $e");
    }
  }

  Future<String?> uploadImage(XFile file, String folder) async {
    if (_storage == null) {
      debugPrint("❌ Erreur: Firebase Storage n'est pas initialisé.");
      return null;
    }
    
    try {
      debugPrint("--- Début Upload ---");
      String fileName = path.basename(file.path);
      if (fileName.isEmpty || fileName.contains('blob')) {
        fileName = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      }
      
      Reference ref = _storage!.ref().child('$folder/$fileName');
      
      final metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {'picked-name': file.name},
      );

      UploadTask uploadTask;
      if (kIsWeb) {
        debugPrint("Lecture des données (Web)...");
        final bytes = await file.readAsBytes();
        debugPrint("Envoi putData (${bytes.length} bytes)...");
        uploadTask = ref.putData(bytes, metadata);
      } else {
        uploadTask = ref.putFile(File(file.path), metadata);
      }
      
      // Sur le Web, on attend souvent directement le résultat du future
      final TaskSnapshot snapshot = await uploadTask;
      debugPrint("Upload terminé, récupération de l'URL...");
      
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint("✅ Succès: $downloadUrl");
      return downloadUrl;
      
    } catch (e) {
      debugPrint("❌ Erreur critique lors de l'upload: $e");
      return null;
    }
  }
}
