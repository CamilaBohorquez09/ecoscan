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

List<String> materiales(Map p) {
  final t = (p['packaging_tags'] ?? []).join(' ').toString().toLowerCase();
  bool tiene(String patron) => RegExp(patron).hasMatch(t);
  return [
    if (tiene('plastic|pet')) 'Plástico',
    if (tiene('paper|cardboard|carton')) 'Papel y cartón',
    if (tiene('glass')) 'Vidrio',
    if (tiene('metal|alumin|steel|can\\b')) 'Metal',
  ];
}

String accionRecomendada(Map p) {
  final lista = materiales(p);
  if (lista.contains('Vidrio')) return 'Reutilizar';
  if (lista.isNotEmpty) return 'Reciclar';
  return 'Reducir';
}

class Productos extends StatefulWidget {
  const Productos({super.key});
  @override
  State<Productos> createState() => _ProductosState();
}

class _ProductosState extends State<Productos> {
  String categoria = 'beverages';
  String busqueda = '';
  String material = 'Todos';
  String accion = 'Todas';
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: TextField(
            decoration: const InputDecoration(
              labelText: 'Buscar producto por nombre',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) => setState(() => busqueda = value.trim()),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final m in [
              'Todos',
              'Plástico',
              'Papel y cartón',
              'Vidrio',
              'Metal',
            ])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ChoiceChip(
                  label: Text(m),
                  selected: material == m,
                  onSelected: (_) => setState(() => material = m),
                ),
              ),
          ]),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final r in ['Todas', ...acciones3R])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: ChoiceChip(
                  label: Text(r),
                  selected: accion == r,
                  onSelected: (_) => setState(() => accion = r),
                ),
              ),
          ]),
        ),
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
              final consulta = busqueda.toLowerCase();
              final filtrados = s.data!.where((p) {
                final nombre = '${p['product_name'] ?? ''} ${p['brands'] ?? ''}'
                    .toLowerCase();
                final listaMateriales = materiales(p);
                return nombre.contains(consulta) &&
                    (material == 'Todos' ||
                        listaMateriales.contains(material)) &&
                    (accion == 'Todas' || accionRecomendada(p) == accion);
              }).toList();
              if (filtrados.isEmpty) {
                return const Center(
                    child: Text('No hay productos que coincidan'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: filtrados.length,
                itemBuilder: (context, index) {
                  final p = filtrados[index];
                  final listaMateriales = materiales(p);
                  return Card(
                    child: ListTile(
                      leading: SizedBox(width: 56, height: 56, child: foto(p)),
                      title: Text(p['product_name'] ?? 'Producto sin nombre'),
                      subtitle: Text(
                        '${listaMateriales.isEmpty ? 'Material sin datos' : listaMateriales.join(', ')} · ${accionRecomendada(p)}',
                      ),
                      isThreeLine: false,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => Detalle(p))),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]);
}

class Detalle extends StatelessWidget {
  final Map p;
  const Detalle(this.p, {super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(p['product_name'])),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          SizedBox(height: 200, child: foto(p)),
          Text('Marca: ${p['brands'] ?? 'Sin dato'}'),
          const SizedBox(height: 16),
          const Text('Cómo reciclar su empaque'),
          if (materiales(p).isEmpty)
            const Text('La API no tiene datos de empaque de este producto.'),
          for (final m in materiales(p))
            ListTile(
              leading: Icon(Icons.delete, color: contenedores[m]!.$1),
              title: Text(m),
              subtitle: Text(contenedores[m]!.$2),
            ),
        ]),
      );
}
