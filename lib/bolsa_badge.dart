import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'bolsa_provider.dart';
import 'screens/bolsa_screen.dart';

class BolsaBadge extends StatelessWidget {
  const BolsaBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cantidad = context.watch<BolsaProvider>().cantidad;

    return IconButton(
      tooltip: 'Mi bolsa de reciclaje',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const BolsaScreen()),
        );
      },
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.recycling),
          if (cantidad > 0)
            Positioned(
              right: -6,
              top: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  cantidad > 99 ? '99+' : '$cantidad',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}