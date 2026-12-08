class BolsaItem {
  final String id;
  final String nombre;
  final String centroNombre;
  final String unidad;
  final double puntosPorUnidad;
  int cantidad;

  BolsaItem({
    required this.id,
    required this.nombre,
    this.centroNombre = '',
    this.unidad = 'kg',
    required this.puntosPorUnidad,
    this.cantidad = 1,
  });

  double get subtotalPuntos => puntosPorUnidad * cantidad;
}