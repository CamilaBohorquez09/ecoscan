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
  Future<void> capturar() async {
    try {
      final foto = await ImagePicker()
          .pickImage(source: ImageSource.camera, maxWidth: 1000);
      if (foto == null || !mounted) return;
      // El usuario clasifica el residuo que fotografió
      final tipo = await showDialog<String>(
        context: context,
        builder: (c) => SimpleDialog(
          title: const Text('¿Qué tipo de residuo es?'),
          children: [
            for (final t in contenedores.keys)
              SimpleDialogOption(
                  onPressed: () => Navigator.pop(c, t), child: Text(t)),
          ],
        ),
      );
      if (tipo == null) return;
      residuos.add((ruta: foto.path, tipo: tipo));
      puntos.value += 10;
      if (mounted) setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No se pudo abrir la cámara. Revisa los permisos.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: capturar,
          icon: const Icon(Icons.camera_alt),
          label: const Text('Tomar foto'),
        ),
        body: Column(children: [
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Las fotos se quedan en tu dispositivo; no se suben.'),
          ),
          Expanded(
            child: residuos.isEmpty
                ? const Center(
                    child: Text('Toma una foto de tu primer residuo'))
                : ListView(children: [
                    for (final r in residuos.reversed)
                      ListTile(
                        leading: residue_image.build(r.ruta, width: 56),
                        title: Text(r.tipo),
                        subtitle: Text(contenedores[r.tipo]!.$2),
                        trailing:
                            Icon(Icons.delete, color: contenedores[r.tipo]!.$1),
                      ),
                  ]),
          ),
        ]),
      );
}
