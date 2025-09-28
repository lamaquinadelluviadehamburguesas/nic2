import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../Models/usuario.dart';

class Firestoreservice {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Firestoreservice();

  FirebaseFirestore getDb() {
    return _db;
  }

  // Obtener usuario actual
  Future<Usuario?> getCurrentUser() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _db.collection('Usuario').doc(user.uid).get();
      if (doc.exists) {
        return Usuario.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  // Crear o actualizar usuario
  Future<bool> saveUser(Usuario usuario) async {
    try {
      await _db.collection('Usuario').doc(usuario.id).set(usuario.toFirestore());
      return true;
    } catch (e) {
      print('Error saving user: $e');
      return false;
    }
  }

  // Actualizar perfil de usuario
  Future<bool> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await _db.collection('Usuario').doc(userId).update(updates);
      return true;
    } catch (e) {
      print('Error updating user profile: $e');
      return false;
    }
  }

  // Obtener usuario por ID
  Future<Usuario?> getUserById(String userId) async {
    try {
      final doc = await _db.collection('Usuario').doc(userId).get();
      if (doc.exists) {
        return Usuario.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('Error getting user by ID: $e');
      return null;
    }
  }
}