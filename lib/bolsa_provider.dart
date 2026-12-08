import 'package:flutter/material.dart';
import 'models/bolsa_item.dart';

class BolsaProvider extends ChangeNotifier {
  final Map<String, BolsaItem> _items = {};

  static const Map<String, double> _puntosPorMaterial = {
    'Plástico': 15,
    'Vidrio': 10,
    'Papel': 10,
    'Cartón': 12,
    'Metal': 20,
    'Electrónicos': 30,
  };

  List<BolsaItem> get items => _items.values.toList();

  int get cantidad =>
      _items.values.fold(0, (suma, item) => suma + item.cantidad);

  double get totalPuntos =>
      _items.values.fold(0.0, (suma, item) => suma + item.subtotalPuntos);

  bool get estaVacio => _items.isEmpty;

  void agregarMaterial(String material, {String centroNombre = ''}) {
    final id = '${centroNombre.toLowerCase()}_${material.toLowerCase()}';
    final puntos = _puntosPorMaterial[material] ?? 10;
    agregar(
      id: id,
      nombre: material,
      centroNombre: centroNombre,
      unidad: 'kg',
      puntosPorUnidad: puntos,
    );
  }

  void agregar({
    required String id,
    required String nombre,
    String centroNombre = '',
    String unidad = 'kg',
    double puntosPorUnidad = 10,
  }) {
    final existente = _items[id];
    if (existente != null) {
      existente.cantidad++;
    } else {
      _items[id] = BolsaItem(
        id: id,
        nombre: nombre,
        centroNombre: centroNombre,
        unidad: unidad,
        puntosPorUnidad: puntosPorUnidad,
      );
    }
    notifyListeners();
  }

  void quitarUno(String id) {
    final item = _items[id];
    if (item == null) return;
    if (item.cantidad > 1) {
      item.cantidad--;
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void eliminar(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void vaciar() {
    _items.clear();
    notifyListeners();
  }
}