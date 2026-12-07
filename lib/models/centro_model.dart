const String kRutaImagenes = 'assets/images/';

class Centro {
  final int id;
  final String nombre;
  final String direccion;
  final String horario;
  final String imagen;
  final List<String> materiales;

  const Centro({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.horario,
    required this.imagen,
    required this.materiales,
  });

  bool get imagenEsUrl =>
      imagen.startsWith('http://') || imagen.startsWith('https://');

  String get rutaImagen => imagenEsUrl ? imagen : '$kRutaImagenes$imagen';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'direccion': direccion,
      'horario': horario,
      'imagen': imagen,
      'materiales': materiales,
    };
  }

  /// Lee un documento de Firestore de forma tolerante:
  /// - id como número o texto ("01"); si falta, usa el ID del documento.
  /// - imagen en el campo `imagen` o `imagenes`, con o sin "assets/images/".
  /// - materiales como lista o como texto separado por comas
  ///   ("Papel, Carton"), igualando acentos y mayúsculas con materialesDemo.
  factory Centro.fromMap(Map<String, dynamic> data, {String? docId}) {
    return Centro(
      id: _aEntero(data['id']) ?? _aEntero(docId) ?? 0,
      nombre: data['nombre']?.toString() ?? 'Sin nombre',
      direccion: data['direccion']?.toString() ?? '',
      horario: data['horario']?.toString() ?? '',
      imagen: _normalizarImagen(
        (data['imagen'] ?? data['imagenes'])?.toString() ?? '',
      ),
      materiales: _aListaMateriales(data['materiales']),
    );
  }

  static int? _aEntero(Object? valor) {
    if (valor is num) return valor.toInt();
    if (valor is String) return int.tryParse(valor.trim());
    return null;
  }

  static String _normalizarImagen(String ruta) {
    final r = ruta.trim();
    return r.startsWith(kRutaImagenes) ? r.substring(kRutaImagenes.length) : r;
  }

  static List<String> _aListaMateriales(Object? valor) {
    final Iterable<String> crudos = valor is List
        ? valor.map((m) => m.toString())
        : valor is String
            ? valor.split(',')
            : const <String>[];
    return crudos
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .map(_materialCanonico)
        .toList();
  }

  static String _sinAcentos(String texto) {
    const con = 'áéíóúüñ';
    const sin = 'aeiouun';
    var r = texto.toLowerCase().trim();
    for (var i = 0; i < con.length; i++) {
      r = r.replaceAll(con[i], sin[i]);
    }
    return r;
  }

  static String _materialCanonico(String material) {
    final clave = _sinAcentos(material);
    for (final oficial in materialesDemo) {
      if (_sinAcentos(oficial) == clave) return oficial;
    }
    return material;
  }
}

const List<String> materialesDemo = [
  'Plástico',
  'Vidrio',
  'Papel',
  'Cartón',
  'Metal',
  'Electrónicos',
];

const List<Centro> centrosDemo = [
  Centro(
    id: 1,
    nombre: 'Acopio Pachuca PetStar',
    direccion: 'Epazoyucan, Hgo.',
    horario: 'Lun a Vie 9:00 a 17:00',
    imagen: 'centro_01.png',
    materiales: ['Papel', 'Cartón'],
  ),
  Centro(
    id: 2,
    nombre: 'RECICLADORA PERCHA',
    direccion: 'Blvd. Ramón G. Bonfil 6, Pachuca',
    horario: 'Lun a Sab 8:00 a 14:00',
    imagen: 'centro_02.png',
    materiales: ['Plástico', 'Vidrio', 'Metal'],
  ),
  Centro(
    id: 3,
    nombre: 'RECICLUM',
    direccion: 'Blvd. Felipe Angeles 1604, Santa Julia',
    horario: 'Lun a Vie 8:00 a 15:00',
    imagen: 'centro_03.png',
    materiales: ['Plástico', 'Papel'],
  ),
  Centro(
    id: 4,
    nombre: 'Recicladora Dos7',
    direccion: 'C. 19 de Junio 214, San Pedro Nopancalco',
    horario: 'Sab y Dom 9:00 a 13:00',
    imagen: 'centro_04.png',
    materiales: ['Electrónicos', 'Metal'],
  ),
  Centro(
    id: 5,
    nombre: 'Grupo Continental Pet',
    direccion: 'Pachuca - Sahagún Parque Industrial Km 5.3 35',
    horario: 'Lun a Vie 10:00 a 18:00',
    imagen: 'centro_05.png',
    materiales: ['Vidrio', 'Cartón'],
  ),
];