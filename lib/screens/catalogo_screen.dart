import 'package:flutter/material.dart';

import '../auth_repository.dart';
import '../core/centro_card.dart';
import '../core/opcion_chip.dart';
import '../models/centro_model.dart';
import '../data/centro_repo.dart';
import 'centro_form_screen.dart';
import 'detalle_screen.dart';

class CatalogoScreen extends StatefulWidget {
  final String materialInicial;

  const CatalogoScreen({super.key, this.materialInicial = 'Todos'});

  @override
  State<CatalogoScreen> createState() => _CatalogoScreenState();
}

class _CatalogoScreenState extends State<CatalogoScreen> {
  final CentroRepo _repo = CentroRepo();
  String matSelec = 'Todos';
  String texBus = '';
  bool esAdmin = false;

  @override
  void initState() {
    super.initState();
    matSelec = widget.materialInicial;
    _repo.asegurarCarga();
    _verificarAdmin();
  }

  Future<void> _verificarAdmin() async {
    try {
      final admin = await AuthRepository().esAdmin();
      if (!mounted) return;
      setState(() => esAdmin = admin);
    } catch (e) {
      debugPrint('Error al verificar rol: $e');
    }
  }

  Future<void> _nuevoCentro() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const CentroFormScreen()),
    );
  }

  Future<void> _importarEjemplos() async {
    try {
      await _repo.importarEjemplos();
    } catch (e) {
      debugPrint('Error al importar ejemplos: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudieron importar los centros.')),
      );
    }
  }

  Widget _contenidoLista(List<Centro> lista) {
    if (_repo.cargando && !_repo.hayCentros) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_repo.error != null && !_repo.hayCentros) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_repo.error!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _repo.cargar(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    if (!_repo.hayCentros) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Aún no hay centros registrados.'),
            if (esAdmin) ...[
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _importarEjemplos,
                icon: const Icon(Icons.download),
                label: const Text('Importar centros de ejemplo'),
              ),
            ],
          ],
        ),
      );
    }
    if (lista.isEmpty) {
      return const Center(
        child: Text('No encontramos centros con esos filtros'),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: lista.map((centro) {
        return CentroCard(
          nombre: centro.nombre,
          direccion: centro.direccion,
          materiales: centro.materiales.join(', '),
          rutaImagen: centro.rutaImagen,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    DetalleScreen(centro: centro, esAdmin: esAdmin),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtros = ['Todos'] + materialesDemo;

    return ListenableBuilder(
      listenable: _repo,
      builder: (context, _) {
        final lista = _repo.filtrar(texBus, matSelec);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Centros de acopio'),
            actions: [
              if (esAdmin)
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Agregar centro',
                  onPressed: _nuevoCentro,
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Buscar por nombre...',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (texto) {
                        setState(() {
                          texBus = texto;
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: filtros.map((material) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: OpcionChip(
                            texto: material,
                            seleccionado: material == matSelec,
                            onTap: () {
                              setState(() {
                                matSelec = material;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('${lista.length} centros'),
                    ),
                  ),
                  Expanded(child: _contenidoLista(lista)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}