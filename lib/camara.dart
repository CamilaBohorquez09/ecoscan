import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'data.dart';
import 'residue_image_stub.dart'
    if (dart.library.io) 'residue_image_io.dart'
    if (dart.library.html) 'residue_image_web.dart' as residue_image;

class Camara extends StatefulWidget {
  const Camara({super.key});
  @override
  State<Camara> createState() => _CamaraState();
}

class _CamaraState extends State<Camara> {
  String _busqueda = '';
  String _tipoSeleccionado = 'Todos';
  String _accionSeleccionada = 'Todas';

  Future<void> capturar() async {
    try {
      final foto = await ImagePicker()
          .pickImage(source: ImageSource.camera, maxWidth: 1000);
      if (foto == null || !mounted) return;
      final registro = await _pedirDatosResiduo();
      if (registro == null) return;
      residuos.add((
        ruta: foto.path,
        tipo: registro.tipo,
        nombre: registro.nombre,
        accion: registro.accion,
      ));
      puntos.value += 10;
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No se pudo abrir la cámara. Revisa los permisos.')));
    }
  }

  Future<({String nombre, String tipo, String accion})?> _pedirDatosResiduo() {
    final nombreController = TextEditingController();
    var tipo = contenedores.keys.first;
    var accion = acciones3R.first;
    var intentoGuardar = false;

    return showDialog<({String nombre, String tipo, String accion})>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Describe el residuo'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: InputDecoration(
                    labelText: 'Nombre',
                    errorText:
                        intentoGuardar && nombreController.text.trim().isEmpty
                            ? 'Escribe un nombre'
                            : null,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: tipo,
                  decoration: const InputDecoration(labelText: 'Material'),
                  items: [
                    for (final material in contenedores.keys)
                      DropdownMenuItem(value: material, child: Text(material)),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => tipo = value);
                  },
                ),
                DropdownButtonFormField<String>(
                  value: accion,
                  decoration: const InputDecoration(labelText: 'Acción 3R'),
                  items: [
                    for (final opcion in acciones3R)
                      DropdownMenuItem(value: opcion, child: Text(opcion)),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => accion = value);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                if (nombreController.text.trim().isEmpty) {
                  setDialogState(() => intentoGuardar = true);
                  return;
                }
                Navigator.pop(context, (
                  nombre: nombreController.text.trim(),
                  tipo: tipo,
                  accion: accion,
                ));
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    ).whenComplete(nombreController.dispose);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: capturar,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Tomar foto'),
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar por nombre',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => _busqueda = value.trim()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final tipo in ['Todos', ...contenedores.keys])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    label: Text(tipo),
                    selected: _tipoSeleccionado == tipo,
                    onSelected: (_) => setState(() => _tipoSeleccionado = tipo),
                  ),
                ),
            ]),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final accion in ['Todas', ...acciones3R])
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: ChoiceChip(
                    label: Text(accion),
                    selected: _accionSeleccionada == accion,
                    onSelected: (_) =>
                        setState(() => _accionSeleccionada = accion),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: residuos.isEmpty
                ? const Center(
                    child: Text('Toma una foto de tu primer residuo'))
                : Builder(builder: (context) {
                    final consulta = _busqueda.toLowerCase();
                    final filtrados = residuos.reversed.where((r) {
                      final coincideNombre =
                          r.nombre.toLowerCase().contains(consulta);
                      final coincideTipo = _tipoSeleccionado == 'Todos' ||
                          r.tipo == _tipoSeleccionado;
                      final coincideAccion = _accionSeleccionada == 'Todas' ||
                          r.accion == _accionSeleccionada;
                      return coincideNombre && coincideTipo && coincideAccion;
                    }).toList();
                    if (filtrados.isEmpty) {
                      return const Center(
                          child: Text('No hay residuos que coincidan'));
                    }
                    return ListView.builder(
                      itemCount: filtrados.length,
                      itemBuilder: (context, index) {
                        final r = filtrados[index];
                        return ListTile(
                          leading: residue_image.build(r.ruta, width: 56),
                          title: Text(r.nombre),
                          subtitle: Text(
                              '${r.tipo} · ${r.accion} — ${contenedores[r.tipo]!.$2}'),
                          trailing: IconButton(
                            tooltip: 'Eliminar residuo',
                            icon: Icon(Icons.delete,
                                color: contenedores[r.tipo]!.$1),
                            onPressed: () => setState(() => residuos.remove(r)),
                          ),
                        );
                      },
                    );
                  }),
          ),
        ]),
      );
}
