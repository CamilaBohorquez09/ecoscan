import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'data.dart';

const retos = [
  'Usa una botella reutilizable hoy',
  'Lleva tu bolsa de tela',
  'Apaga las luces que no uses',
  'Separa tus residuos orgánicos',
  'Rechaza un sorbete plástico',
];

class Reto extends StatefulWidget {
  const Reto({super.key});
  @override
  State<Reto> createState() => _RetoState();
}

class _RetoState extends State<Reto> {
  StreamSubscription? sensor;
  double x = 0, y = 0, z = 0;
  String? reto;
  String mensaje = 'Agita el teléfono para recibir un reto';

  @override
  void initState() {
    super.initState();
    sensor = userAccelerometerEventStream(
            samplingPeriod: SensorInterval.uiInterval)
        .listen((e) {
      setState(() {
        x = e.x;
        y = e.y;
        z = e.z;
        // Magnitud del movimiento (sin gravedad)
        if (reto == null && sqrt(x * x + y * y + z * z) > 12) {
          reto = retos[Random().nextInt(retos.length)];
        }
      });
    }, onError: (_) {
      setState(() => mensaje = 'Este dispositivo no tiene acelerómetro');
    });
  }

  @override
  void dispose() {
    sensor?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.vibration, size: 80),
            Text(reto ?? mensaje,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            if (reto != null)
              FilledButton(
                onPressed: () => setState(() {
                  puntos.value += 20;
                  reto = null;
                }),
                child: const Text('Cumplí el reto (+20 puntos)'),
              ),
            const SizedBox(height: 24),
            Text('X: ${x.toStringAsFixed(1)}  Y: ${y.toStringAsFixed(1)}  '
                'Z: ${z.toStringAsFixed(1)}'),
          ]),
        ),
      );
}
