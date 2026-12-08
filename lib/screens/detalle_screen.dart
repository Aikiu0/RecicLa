import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../bolsa_badge.dart';
import '../bolsa_provider.dart';
import '../centro_imagen.dart';
import '../core/core_theme.dart';
import '../core/custom_button.dart';
import '../data/centro_repo.dart';
import '../models/centro_model.dart';
import '../recicla_provider.dart';
import 'centro_form_screen.dart';

class DetalleScreen extends StatelessWidget {
  final Centro centro;
  final bool esAdmin;

  const DetalleScreen({super.key, required this.centro, this.esAdmin = false});

  Future<void> _editar(BuildContext context) async {
    final cambio = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CentroFormScreen(centro: centro),
      ),
    );
    if (cambio == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _eliminar(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar centro'),
        content: Text(
          '¿Seguro que deseas eliminar "${centro.nombre}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true) return;
    if (!context.mounted) return;

    final recicla = context.read<ReciclaProvider>();
    try {
      await CentroRepo().eliminar(centro.id);
      recicla.quitarFavorito(centro.id);
      if (context.mounted) Navigator.pop(context, true);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al eliminar el centro: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final esFavorito = context.watch<ReciclaProvider>().esFavorito(centro.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(centro.nombre),
        actions: [
          const BolsaBadge(),
          if (esAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: 'Editar',
              onPressed: () => _editar(context),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              tooltip: 'Eliminar',
              onPressed: () => _eliminar(context),
            ),
          ],
          IconButton(
            icon: Icon(
              esFavorito ? Icons.favorite : Icons.favorite_border,
              color: esFavorito ? Colors.redAccent : Colors.white,
            ),
            onPressed: () {
              context.read<ReciclaProvider>().alternarFavorito(centro.id);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CentroImagen(imagen: centro.imagen, height: 200),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  centro.nombre,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                _InfoRow(
                  icon: Icons.place,
                  titulo: 'Dirección',
                  valor: centro.direccion,
                ),
                const SizedBox(height: AppSpacing.sm),
                _InfoRow(
                  icon: Icons.schedule,
                  titulo: 'Horario',
                  valor: centro.horario,
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Materiales que recibe',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: centro.materiales.map((material) {
                    return ActionChip(
                      avatar: const Icon(
                        Icons.add,
                        size: 18,
                        color: AppColors.primario,
                      ),
                      label: Text(material),
                      backgroundColor: AppColors.primarioClaro,
                      onPressed: () {
                        context.read<BolsaProvider>().agregarMaterial(
                              material,
                              centroNombre: centro.nombre,
                            );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '$material (${centro.nombre}) agregado a tu bolsa',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                CustomButton(
                  texto: esFavorito
                      ? 'Quitar de favoritos'
                      : 'Guardar en favoritos',
                  icono: esFavorito ? Icons.favorite : Icons.favorite_border,
                  onPressed: () {
                    context.read<ReciclaProvider>().alternarFavorito(centro.id);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String valor;

  const _InfoRow({
    required this.icon,
    required this.titulo,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primario),
        const SizedBox(width: AppSpacing.sm),
        Text('$titulo: ', style: const TextStyle(fontWeight: FontWeight.w600)),
        Expanded(child: Text(valor)),
      ],
    );
  }
}