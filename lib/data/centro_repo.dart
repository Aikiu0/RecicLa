import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/centro_model.dart';

/// Repositorio único (singleton) de centros. Guarda una copia en memoria
/// y avisa a las pantallas cuando cambia (ChangeNotifier).
class CentroRepo extends ChangeNotifier {
  static final CentroRepo _instancia = CentroRepo._();
  factory CentroRepo() => _instancia;
  CentroRepo._();

  CollectionReference<Map<String, dynamic>> get _coleccion =>
      FirebaseFirestore.instance.collection('centros');

  List<Centro> _centros = [];
  // id numérico del centro -> ID real del documento en Firestore
  // (puede ser "01" o "1", según cómo se creó).
  final Map<int, String> _docIds = {};
  bool _cargando = false;
  bool _intentado = false;
  String? error;

  bool get cargando => _cargando;
  bool get hayCentros => _centros.isNotEmpty;

  /// Dispara la primera carga si aún no se ha hecho.
  void asegurarCarga() {
    if (!_intentado && !_cargando) cargar();
  }

  Future<void> cargar() async {
    _cargando = true;
    _intentado = true;
    error = null;
    // Garantiza que el notifyListeners final nunca ocurra durante un build
    await Future<void>.microtask(() {});
    try {
      final snapshot = await _coleccion.get();
      _docIds.clear();
      _centros = snapshot.docs.map((d) {
        final centro = Centro.fromMap(d.data(), docId: d.id);
        _docIds[centro.id] = d.id;
        return centro;
      }).toList()
        ..sort((a, b) => a.id.compareTo(b.id));
    } catch (e) {
      debugPrint('Error al cargar centros: $e');
      error = 'No se pudieron cargar los centros. Inténtalo de nuevo.';
      _centros = [];
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  List<Centro> obtenerCentros() {
    asegurarCarga();
    return _centros;
  }

  List<Centro> filtrar(String texto, String material) {
    return obtenerCentros().where((centro) {
      final coincideMaterial =
          material == 'Todos' || centro.materiales.contains(material);
      final coincideBusqueda = centro.nombre.toLowerCase().contains(
        texto.toLowerCase(),
      );
      return coincideMaterial && coincideBusqueda;
    }).toList();
  }

  List<Centro> obtenerPorIds(List<int> ids) {
    return obtenerCentros().where((centro) => ids.contains(centro.id)).toList();
  }

  // ---------- Operaciones de admin ----------

  /// Crea o actualiza (el ID del documento es el id numérico del centro).
  Future<void> guardar(Centro centro) async {
    final docId = _docIds[centro.id] ?? centro.id.toString();
    await _coleccion.doc(docId).set(centro.toMap());
    _docIds[centro.id] = docId;
    final indice = _centros.indexWhere((c) => c.id == centro.id);
    if (indice >= 0) {
      _centros[indice] = centro;
    } else {
      _centros.add(centro);
    }
    _centros.sort((a, b) => a.id.compareTo(b.id));
    notifyListeners();
  }

  Future<void> eliminar(int id) async {
    final docId = _docIds[id] ?? id.toString();
    await _coleccion.doc(docId).delete();
    _docIds.remove(id);
    _centros.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  /// Copia los centros de centrosDemo a Firestore (usa los mismos IDs 1..5,
  /// así los favoritos siguen apuntando al centro correcto).
  Future<void> importarEjemplos() async {
    final batch = FirebaseFirestore.instance.batch();
    for (final centro in centrosDemo) {
      batch.set(_coleccion.doc(centro.id.toString()), centro.toMap());
    }
    await batch.commit();
    await cargar();
  }
}