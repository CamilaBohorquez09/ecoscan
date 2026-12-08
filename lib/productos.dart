import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'data.dart';

const categorias = {
  'Bebidas': 'beverages',
  'Snacks': 'snacks',
  'Lácteos': 'dairies',
  'Enlatados': 'canned-foods',
};
final cache = <String, List>{};

// Consumo de la API REST de Open Food Facts
Future<List> consultar(String categoria) async {
  if (cache.containsKey(categoria)) return cache[categoria]!;
  final url = Uri.https('world.openfoodfacts.org', '/api/v2/search', {
    'categories_tags_en': categoria,
    'fields': 'product_name,brands,image_front_small_url,packaging_tags',
    'page_size': '20',
  });
  final r = await http.get(url, headers: {
    'User-Agent': 'EcoScan/1.0 (proyecto academico)'
  }).timeout(const Duration(seconds: 20));
  if (r.statusCode != 200) throw Exception('Error ${r.statusCode}');
  final lista = (jsonDecode(r.body)['products'] as List)
      .where((p) => (p['product_name'] ?? '').toString().isNotEmpty)
      .toList();
  return cache[categoria] = lista;
}

Widget foto(Map p) => Image.network(p['image_front_small_url'] ?? '',
    errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported));

class Productos extends StatefulWidget {
  const Productos({super.key});
  @override
  State<Productos> createState() => _ProductosState();
}

class _ProductosState extends State<Productos> {
  String categoria = 'beverages';
  late Future<List> datos = consultar(categoria);

  void cargar(String c) => setState(() {
        categoria = c;
        datos = consultar(c);
      });

  @override
  Widget build(BuildContext context) => Column(children: [
        Wrap(spacing: 8, children: [
          for (final c in categorias.entries)
            ChoiceChip(
              label: Text(c.key),
              selected: categoria == c.value,
              onSelected: (_) => cargar(c.value),
            ),
        ]),
        Expanded(
          child: FutureBuilder<List>(
            future: datos,
            builder: (context, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.hasError) {
                return Center(
                  child: FilledButton(
                    onPressed: () => cargar(categoria),
                    child: const Text('No se pudo conectar. Reintentar'),
                  ),
                );
              }
              if (s.data!.isEmpty) {
                return const Center(child: Text('No hay productos'));
              }
              return GridView.count(
                crossAxisCount: 2,
                padding: const EdgeInsets.all(8),
                children: [
                  for (final p in s.data!)
                    Card(
                      child: InkWell(
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => Detalle(p))),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(children: [
                            Expanded(child: foto(p)),
                            Text(p['product_name'],
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                          ]),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ]);
}

class Detalle extends StatelessWidget {
  final Map p;
  const Detalle(this.p, {super.key});

  // Relaciona las etiquetas de empaque de la API con un contenedor
  List<String> materiales() {
    final t = (p['packaging_tags'] ?? []).join(' ').toString().toLowerCase();
    bool tiene(String patron) => RegExp(patron).hasMatch(t);
    return [
      if (tiene('plastic|pet')) 'Plástico',
      if (tiene('paper|cardboard|carton')) 'Papel y cartón',
      if (tiene('glass')) 'Vidrio',
      if (tiene('metal|alumin|steel|can\\b')) 'Metal',
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(p['product_name'])),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          SizedBox(height: 200, child: foto(p)),
          Text('Marca: ${p['brands'] ?? 'Sin dato'}'),
          const SizedBox(height: 16),
          const Text('Cómo reciclar su empaque'),
          if (materiales().isEmpty)
            const Text('La API no tiene datos de empaque de este producto.'),
          for (final m in materiales())
            ListTile(
              leading: Icon(Icons.delete, color: contenedores[m]!.$1),
              title: Text(m),
              subtitle: Text(contenedores[m]!.$2),
            ),
        ]),
      );
}
