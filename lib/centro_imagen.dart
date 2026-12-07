import 'package:flutter/material.dart';

import '../models/centro_model.dart';
import '../core/core_theme.dart';

/// Muestra la imagen de un centro: archivo en assets/images o URL https.
class CentroImagen extends StatelessWidget {
  final String imagen;
  final double height;

  const CentroImagen({super.key, required this.imagen, this.height = 200});

  Widget _placeholder() {
    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.primarioClaro,
      child: const Icon(Icons.recycling, size: 64, color: AppColors.primario),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ruta = imagen.trim();
    if (ruta.isEmpty) return _placeholder();

    if (ruta.startsWith('http://') || ruta.startsWith('https://')) {
      return Image.network(
        ruta,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progreso) {
          if (progreso == null) return child;
          return SizedBox(
            height: height,
            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        },
        errorBuilder: (context, error, stack) => _placeholder(),
      );
    }

    return Image.asset(
      '$kRutaImagenes$ruta',
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => _placeholder(),
    );
  }
}