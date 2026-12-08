
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/centro_model.dart';

/// Repositorio único (Singleton) de centros.
/// Guarda una copia en memoria y notifica a las pantallas
/// cuando se producen cambios.
class CentroRepo extends ChangeNotifier {
  // ---------- Singleton ----------

  static final CentroRepo _instancia = CentroRepo._();

  factory CentroRepo() => _instancia;

  CentroRepo._();

  // ---------- Firestore ----------

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      FirebaseFirestore.instance.collection('centros');

  // ---------- Variables ----------

  List<Centro> _centros = [];

  // ID numérico del centro -> ID real del documento Firestore.
  final Map<int, String> _docIds = {};

  bool _cargando = false;
  bool _intentado = false;

  String? error;

  // ---------- Getters ----------

  bool get cargando => _cargando;

  bool get hayCentros => _centros.isNotEmpty;

  // ---------- Carga de centros ----------

  /// Inicia la primera carga si todavía no se ha realizado.
  void asegurarCarga() {
    if (!_intentado && !_cargando) {
      unawaited(cargar());
    }
  }

  /// Obtiene todos los centros almacenados en Firestore.
  Future<void> cargar() async {
    if (_cargando) return;

    _cargando = true;
    _intentado = true;
    error = null;

    // Evita notificaciones durante la construcción de widgets.
    await Future<void>.microtask(() {});

    try {
      final snapshot = await _coleccion.get();

      final nuevosCentros = <Centro>[];
      final nuevosIds = <int, String>{};

      for (final documento in snapshot.docs) {
        final centro = Centro.fromMap(
          documento.data(),
          docId: documento.id,
        );

        nuevosCentros.add(centro);
        nuevosIds[centro.id] = documento.id;
      }

      nuevosCentros.sort((a, b) => a.id.compareTo(b.id));

      _centros = nuevosCentros;

      _docIds
        ..clear()
        ..addAll(nuevosIds);

    } catch (e) {
      debugPrint('Error al cargar centros: $e');

      error = 'No se pudieron cargar los centros. Inténtalo de nuevo.';

      _centros = [];
      _docIds.clear();

    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  // ---------- Consultas ----------

  /// Obtiene todos los centros disponibles.
  List<Centro> obtenerCentros() {
    asegurarCarga();
    return List.unmodifiable(_centros);
  }

  /// Filtra los centros por nombre y material.
  List<Centro> filtrar(String texto, String material) {
    return obtenerCentros().where((centro) {
      final coincideMaterial =
          material == 'Todos' ||
          centro.materiales.contains(material);

      final coincideBusqueda =
          centro.nombre.toLowerCase().contains(
            texto.toLowerCase().trim(),
          );

      return coincideMaterial && coincideBusqueda;
    }).toList();
  }

  /// Obtiene los centros que coinciden con una lista de IDs.
  List<Centro> obtenerPorIds(List<int> ids) {
    return obtenerCentros()
        .where((centro) => ids.contains(centro.id))
        .toList();
  }

  // ---------- Operaciones de administrador ----------

  /// Crea o actualiza un centro en Firestore.
  Future<void> guardar(Centro centro) async {
    try {
      final docId =
          _docIds[centro.id] ?? centro.id.toString();

      await _coleccion.doc(docId).set(centro.toMap());

      _docIds[centro.id] = docId;

      final indice = _centros.indexWhere(
        (c) => c.id == centro.id,
      );

      if (indice >= 0) {
        _centros[indice] = centro;
      } else {
        _centros.add(centro);
      }

      _centros.sort((a, b) => a.id.compareTo(b.id));

      error = null;
      notifyListeners();

    } catch (e) {
      debugPrint('Error al guardar centro: $e');
      error = 'No se pudo guardar el centro.';
      rethrow;
    }
  }

  /// Elimina un centro de Firestore y de la memoria.
  Future<void> eliminar(int id) async {
    try {
      final docId = _docIds[id] ?? id.toString();

      await _coleccion.doc(docId).delete();

      _docIds.remove(id);

      _centros.removeWhere((c) => c.id == id);

      error = null;
      notifyListeners();

    } catch (e) {
      debugPrint('Error al eliminar centro: $e');
      error = 'No se pudo eliminar el centro.';
      rethrow;
    }
  }

  // ---------- Importación de ejemplos ----------

  /// Importa los centros de centrosDemo a Firestore.
  Future<void> importarEjemplos() async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      for (final centro in centrosDemo) {
        batch.set(
          _coleccion.doc(centro.id.toString()),
          centro.toMap(),
        );
      }

      await batch.commit();

      await cargar();

      error = null;

    } catch (e) {
      debugPrint('Error al importar centros de ejemplo: $e');

      error = 'No se pudieron importar los centros.';
      notifyListeners();

      rethrow;
    }
  }
}
