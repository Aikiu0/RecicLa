import 'package:flutter/material.dart';

import '../centro_imagen.dart';
import '../core/opcion_chip.dart';
import '../data/centro_repo.dart';
import '../models/centro_model.dart';

class CentroFormScreen extends StatefulWidget {
  final Centro? centro;
  const CentroFormScreen({super.key, this.centro});

  @override
  State<CentroFormScreen> createState() => _CentroFormScreenState();
}

class _CentroFormScreenState extends State<CentroFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _direccionCtrl;
  late final TextEditingController _horarioCtrl;
  late final TextEditingController _imagenCtrl;
  late final Set<String> _materiales;
  String _vistaPrevia = '';
  bool guardando = false;
  String? error;

  bool get esEdicion => widget.centro != null;

  @override
  void initState() {
    super.initState();
    final c = widget.centro;
    _nombreCtrl = TextEditingController(text: c?.nombre ?? '');
    _direccionCtrl = TextEditingController(text: c?.direccion ?? '');
    _horarioCtrl = TextEditingController(text: c?.horario ?? '');
    _imagenCtrl = TextEditingController(text: c?.imagen ?? '');
    _materiales = {...?c?.materiales};
    _vistaPrevia = _imagenCtrl.text.trim();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _direccionCtrl.dispose();
    _horarioCtrl.dispose();
    _imagenCtrl.dispose();
    super.dispose();
  }

  String? _requerido(String? valor, String mensaje) {
    if (valor == null || valor.trim().isEmpty) return mensaje;
    return null;
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_materiales.isEmpty) {
      setState(() => error = 'Elige al menos un material.');
      return;
    }
    setState(() {
      guardando = true;
      error = null;
    });

    // Conserva el orden de materialesDemo y añade los personalizados al final
    final opciones = [
      ...materialesDemo,
      ..._materiales.where((m) => !materialesDemo.contains(m)),
    ];
    final centro = Centro(
      id: widget.centro?.id ?? DateTime.now().millisecondsSinceEpoch,
      nombre: _nombreCtrl.text.trim(),
      direccion: _direccionCtrl.text.trim(),
      horario: _horarioCtrl.text.trim(),
      imagen: _imagenCtrl.text.trim(),
      materiales: opciones.where(_materiales.contains).toList(),
    );

    try {
      await CentroRepo().guardar(centro);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error al guardar centro: $e');
      if (!mounted) return;
      setState(() => error =
          'No se pudo guardar el centro. Revisa tu conexión o tus permisos.');
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opciones = [
      ...materialesDemo,
      ..._materiales.where((m) => !materialesDemo.contains(m)),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(esEdicion ? 'Editar centro' : 'Nuevo centro')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CentroImagen(imagen: _vistaPrevia, height: 160),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del centro',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _requerido(v, 'Ingresa el nombre'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _direccionCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Dirección',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _requerido(v, 'Ingresa la dirección'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _horarioCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Horario',
                      hintText: 'Ej. Lun a Vie 9:00 a 17:00',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => _requerido(v, 'Ingresa el horario'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _imagenCtrl,
                    decoration: InputDecoration(
                      labelText: 'Imagen',
                      helperText:
                          'Archivo de assets/images (ej. centro_06.png) o enlace https://',
                      helperMaxLines: 2,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.visibility),
                        tooltip: 'Vista previa',
                        onPressed: () => setState(
                          () => _vistaPrevia = _imagenCtrl.text.trim(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Materiales que recibe',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: opciones.map((material) {
                      return OpcionChip(
                        texto: material,
                        seleccionado: _materiales.contains(material),
                        onTap: () {
                          setState(() {
                            if (!_materiales.add(material)) {
                              _materiales.remove(material);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: guardando ? null : _guardar,
                      child: guardando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(esEdicion ? 'Guardar cambios' : 'Agregar centro'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}