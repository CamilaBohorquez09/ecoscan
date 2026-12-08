import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class PuntoReciclaje {
  const PuntoReciclaje({
    required this.nombre,
    required this.ubicacion,
    required this.distanciaMetros,
  });

  final String nombre;
  final LatLng ubicacion;
  final double distanciaMetros;
}

class MapaReciclaje extends StatefulWidget {
  const MapaReciclaje({super.key});

  @override
  State<MapaReciclaje> createState() => _MapaReciclajeState();
}

class _MapaReciclajeState extends State<MapaReciclaje> {
  LatLng? _ubicacionUsuario;
  List<PuntoReciclaje> _puntos = [];
  PuntoReciclaje? _seleccionado;
  String? _error;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _buscarPuntos();
  }

  Future<void> _buscarPuntos() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception('Activa la ubicación del teléfono para buscar puntos.');
      }

      var permiso = await Geolocator.checkPermission();
      if (permiso == LocationPermission.denied) {
        permiso = await Geolocator.requestPermission();
      }
      if (permiso == LocationPermission.denied ||
          permiso == LocationPermission.deniedForever) {
        throw Exception('Permite el acceso a la ubicación para usar el mapa.');
      }

      final posicion = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final ubicacion = LatLng(posicion.latitude, posicion.longitude);
      final puntos = await _consultarPuntos(ubicacion);

      if (!mounted) return;
      setState(() {
        _ubicacionUsuario = ubicacion;
        _puntos = puntos;
        _seleccionado = puntos.isEmpty ? null : puntos.first;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<List<PuntoReciclaje>> _consultarPuntos(LatLng ubicacion) async {
    final latitud = ubicacion.latitude;
    final longitud = ubicacion.longitude;
    final consulta = '''
[out:json][timeout:25];
(
  node(around:15000,$latitud,$longitud)["amenity"="recycling"];
  way(around:15000,$latitud,$longitud)["amenity"="recycling"];
  relation(around:15000,$latitud,$longitud)["amenity"="recycling"];
);
out center tags;
''';
    final respuesta = await http.get(
      Uri.https('overpass-api.de', '/api/interpreter', {'data': consulta}),
      headers: const {'User-Agent': 'EcoScan/1.0'},
    ).timeout(const Duration(seconds: 30));

    if (respuesta.statusCode != 200) {
      throw Exception(
          'El servicio del mapa respondió ${respuesta.statusCode}.');
    }

    final datos = jsonDecode(respuesta.body) as Map<String, dynamic>;
    final elementos = datos['elements'] as List<dynamic>;
    final puntos = <PuntoReciclaje>[];

    for (final elemento in elementos) {
      final item = elemento as Map<String, dynamic>;
      final centro = item['center'] as Map<String, dynamic>?;
      final lat = item['lat'] ?? centro?['lat'];
      final lon = item['lon'] ?? centro?['lon'];
      if (lat is! num || lon is! num) continue;

      final punto = LatLng(lat.toDouble(), lon.toDouble());
      final etiquetas = item['tags'] as Map<String, dynamic>? ?? const {};
      puntos.add(PuntoReciclaje(
        nombre: (etiquetas['name'] as String?) ?? 'Punto de reciclaje',
        ubicacion: punto,
        distanciaMetros: Geolocator.distanceBetween(
          latitud,
          longitud,
          punto.latitude,
          punto.longitude,
        ),
      ));
    }

    puntos.sort((a, b) => a.distanciaMetros.compareTo(b.distanciaMetros));
    return puntos;
  }

  String _distancia(double metros) => metros < 1000
      ? '${metros.round()} m'
      : '${(metros / 1000).toStringAsFixed(1)} km';

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Buscando puntos de reciclaje cercanos…'),
          ],
        ),
      );
    }

    if (_error != null || _ubicacionUsuario == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_off, size: 48),
              const SizedBox(height: 12),
              Text(_error ?? 'No se pudo obtener tu ubicación.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _buscarPuntos,
                icon: const Icon(Icons.refresh),
                label: const Text('Intentar de nuevo'),
              ),
            ],
          ),
        ),
      );
    }

    final usuario = _ubicacionUsuario!;
    return Column(children: [
      Expanded(
        child: FlutterMap(
          options: MapOptions(initialCenter: usuario, initialZoom: 14),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.ecoscan',
            ),
            MarkerLayer(markers: [
              Marker(
                point: usuario,
                width: 48,
                height: 48,
                child:
                    const Icon(Icons.my_location, color: Colors.blue, size: 32),
              ),
              for (final punto in _puntos)
                Marker(
                  point: punto.ubicacion,
                  width: 48,
                  height: 48,
                  child: IconButton(
                    tooltip: punto.nombre,
                    onPressed: () => setState(() => _seleccionado = punto),
                    icon: Icon(
                      Icons.recycling,
                      color: punto == _seleccionado
                          ? Colors.deepOrange
                          : Colors.green.shade800,
                    ),
                  ),
                ),
            ]),
            ExpandableAttributionLayer(
              expandedBuilder: (_) =>
                  const Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
      ),
      if (_seleccionado != null)
        Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            leading: const Icon(Icons.recycling, color: Colors.green),
            title: Text(_seleccionado!.nombre),
            subtitle: Text(
              _seleccionado == _puntos.first
                  ? 'Punto más cercano · ${_distancia(_seleccionado!.distanciaMetros)}'
                  : '${_distancia(_seleccionado!.distanciaMetros)} de distancia',
            ),
          ),
        )
      else
        const Padding(
          padding: EdgeInsets.all(12),
          child: Text('No se encontraron puntos en un radio de 15 km.'),
        ),
      TextButton.icon(
        onPressed: _buscarPuntos,
        icon: const Icon(Icons.refresh),
        label: const Text('Actualizar ubicación'),
      ),
    ]);
  }
}
