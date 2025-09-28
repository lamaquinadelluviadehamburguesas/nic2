import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // Subir imagen de perfil
  Future<String?> uploadProfileImage(String userId, XFile imageFile) async {
    try {
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        final ref = _storage.ref().child('FT_Usuario/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
        final snapshot = await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
        return await snapshot.ref.getDownloadURL();
      } else {
        final ref = _storage.ref().child('FT_Usuario/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
        final uploadTask = ref.putFile(File(imageFile.path));
        final snapshot = await uploadTask;
        final downloadUrl = await snapshot.ref.getDownloadURL();
        return downloadUrl;
      }
    } catch (e) {
      print('Error uploading profile image: $e');
      return null;
    }
  }

  // Subir imagen de producto/servicio
  Future<String?> uploadProductImage(String userId, XFile imageFile, int index) async {
    try {
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        final ref = _storage.ref().child('FT_ProductosYServicios/$userId/product_${index}_${DateTime.now().millisecondsSinceEpoch}.jpg');
        final snapshot = await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
        return await snapshot.ref.getDownloadURL();
      } else {
        final ref = _storage.ref().child('FT_ProductosYServicios/$userId/product_${index}_${DateTime.now().millisecondsSinceEpoch}.jpg');
        final uploadTask = ref.putFile(File(imageFile.path));
        final snapshot = await uploadTask;
        final downloadUrl = await snapshot.ref.getDownloadURL();
        return downloadUrl;
      }
    } catch (e) {
      print('Error uploading product image: $e');
      return null;
    }
  }

  // Eliminar imagen del storage
  Future<bool> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Seleccionar imagen desde galería
  Future<XFile?> pickImageFromGallery() async {
    try {
      if (kIsWeb) {
        FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false, withData: true);
        if (result != null && result.files.isNotEmpty) {
          // Crear un XFile temporal desde bytes para reutilizar la firma
          final PlatformFile f = result.files.first;
          if (f.bytes != null) {
            // Guardar bytes a un objeto XFile virtual usando fromData no existe; usamos una solución: escribir a Blob solo web.
            // En vez de retornar XFile en web, manejaremos por bytes con método específico.
          }
        }
        return null;
      } else {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 80,
        );
        return image;
      }
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  // Seleccionar imagen desde cámara
  Future<XFile?> pickImageFromCamera() async {
    try {
      if (kIsWeb) {
        // Cámara no soportada directamente en web por file_picker
        return null;
      } else {
        final XFile? image = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 80,
        );
        return image;
      }
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  // Mostrar opciones para seleccionar imagen
  Future<XFile?> showImageSourceOptions() async {
    // Este método se implementará en la UI con un showModalBottomSheet
    return null;
  }

  // ---- Métodos específicos WEB ---- //
  Future<Uint8List?> pickImageBytesWeb() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false, withData: true);
      if (result != null && result.files.isNotEmpty) {
        return result.files.first.bytes;
      }
      return null;
    } catch (e) {
      print('Error picking image bytes (web): $e');
      return null;
    }
  }

  Future<String?> uploadProfileImageBytes(String userId, Uint8List bytes) async {
    try {
      final ref = _storage.ref().child('FT_Usuario/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.jpg');
      final snapshot = await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading profile image bytes: $e');
      return null;
    }
  }

  Future<String?> uploadProductImageBytes(String userId, Uint8List bytes, int index) async {
    try {
      final ref = _storage.ref().child('FT_ProductosYServicios/$userId/product_${index}_${DateTime.now().millisecondsSinceEpoch}.jpg');
      final snapshot = await ref.putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Error uploading product image bytes: $e');
      return null;
    }
  }
}
