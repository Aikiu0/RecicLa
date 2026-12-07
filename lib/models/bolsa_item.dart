class BolsaItem {
  final String id;
  final String nombre;
  final String unidad; // Ej: 'kg' o 'pzas'
  final double puntosPorUnidad;
  int cantidad;

  BolsaItem({
    required this.id,
    required this.nombre,
    this.unidad = 'kg',
    required this.puntosPorUnidad,
    this.cantidad = 1,
  });

  double get subtotalPuntos => puntosPorUnidad * cantidad;
}