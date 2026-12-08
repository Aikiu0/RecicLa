import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../bolsa_provider.dart';
import '../models/bolsa_item.dart';

class BolsaScreen extends StatelessWidget {
  const BolsaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bolsa = context.watch<BolsaProvider>();
    final items = bolsa.items;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi bolsa de reciclaje'),
        actions: [
          if (!bolsa.estaVacio)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Vaciar bolsa',
              onPressed: () => context.read<BolsaProvider>().vaciar(),
            ),
        ],
      ),
      body: bolsa.estaVacio
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.recycling_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('Tu bolsa de reciclaje está vacía'),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) =>
                        _FilaBolsa(item: items[index]),
                  ),
                ),
                _ResumenTotal(
                  totalPuntos: bolsa.totalPuntos,
                  onConfirmar: () {
                    context.read<BolsaProvider>().vaciar();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('¡Entrega de reciclaje registrada!'),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

class _FilaBolsa extends StatelessWidget {
  final BolsaItem item;

  const _FilaBolsa({required this.item});

  @override
  Widget build(BuildContext context) {
    final bolsa = context.read<BolsaProvider>();

    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.eco, color: Colors.green, size: 32),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.nombre,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (item.centroNombre.isNotEmpty)
                Row(
                  children: [
                    const Icon(Icons.place, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.centroNombre,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              Text(
                '${item.puntosPorUnidad.toStringAsFixed(0)} pts / ${item.unidad}',
                style: const TextStyle(color: Colors.grey),
              ),
              Text(
                'Subtotal: ${item.subtotalPuntos.toStringAsFixed(0)} EcoPuntos',
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => bolsa.quitarUno(item.id),
            ),
            Text(
              '${item.cantidad}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => bolsa.agregar(
                id: item.id,
                nombre: item.nombre,
                centroNombre: item.centroNombre,
                unidad: item.unidad,
                puntosPorUnidad: item.puntosPorUnidad,
              ),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          tooltip: 'Quitar',
          onPressed: () => bolsa.eliminar(item.id),
        ),
      ],
    );
  }
}

class _ResumenTotal extends StatelessWidget {
  final double totalPuntos;
  final VoidCallback onConfirmar;

  const _ResumenTotal({
    required this.totalPuntos,
    required this.onConfirmar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total estimado',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${totalPuntos.toStringAsFixed(0)} EcoPuntos',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onConfirmar,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Confirmar entrega'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}