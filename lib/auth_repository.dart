import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get usuarioActual => _auth.currentUser;
  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  Future<void> registrar(String correo, String contrasena) async {
    await _auth.createUserWithEmailAndPassword(
        email: correo, password: contrasena);
  }

  Future<void> iniciarSesion(String correo, String contrasena) async {
    await _auth.signInWithEmailAndPassword(
        email: correo, password: contrasena);
  }

  Future<void> cerrarSesion() async {
    await _auth.signOut();
  }

  /// Un usuario es admin si existe el documento admin/{uid}
  /// (el ID del documento debe ser exactamente su UID).
  Future<bool> esAdmin() async {
    final uid = _auth.currentUser?.uid;
    debugPrint('UID actual: $uid');
    if (uid == null) return false;
    final doc = await FirebaseFirestore.instance
        .collection('admin')
        .doc(uid)
        .get();
    return doc.exists;
  }

  static String mensajedeError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta';
      case 'invalid-email':
        return 'El correo no es válido';
      case 'weak-password':
        return 'La contraseña es muy débil, debe tener mínimo 6 caracteres';
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'network-request-failed':
        return 'Sin conexión, inténtalo más tarde';
      default:
        return 'Ocurrió un error inesperado';
    }
  }
}