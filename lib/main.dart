import 'package:flutter/material.dart';
import 'data.dart';
import 'productos.dart';
import 'camara.dart';
import 'mapa_reciclaje.dart';
import 'reto.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'EcoScan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF1B6B45)),
        home: const Login(),
      );
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final form = GlobalKey<FormState>();
  final usuario = TextEditingController();
  final clave = TextEditingController();

  void ingresar() {
    if (!form.currentState!.validate()) return;
    // Validación local
    if (usuario.text.trim() == 'eco' && clave.text == '1234') {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const Inicio()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Usuario o contraseña incorrectos')));
    }
  }

  @override
  void dispose() {
    usuario.dispose();
    clave.dispose();
    super.dispose();
  }

  Widget campo(TextEditingController c, String texto, {bool oculto = false}) =>
      TextFormField(
        controller: c,
        obscureText: oculto,
        decoration: InputDecoration(labelText: texto),
        validator: (v) => v == null || v.isEmpty ? 'Campo obligatorio' : null,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Form(
              key: form,
              child: Column(children: [
                const Icon(Icons.eco, size: 90, color: Color(0xFF1B6B45)),
                const Text('EcoScan', style: TextStyle(fontSize: 32)),
                campo(usuario, 'Usuario'),
                campo(clave, 'Contraseña', oculto: true),
                const SizedBox(height: 24),
                FilledButton(
                    onPressed: ingresar, child: const Text('Ingresar')),
              ]),
            ),
          ),
        ),
      );
}

class Inicio extends StatefulWidget {
  const Inicio({super.key});
  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> {
  int actual = 0;
  static const titulos = [
    'Productos',
    'Mis residuos',
    'Recicladores cercanos',
    'Reto ecológico'
  ];
  static const iconos = [
    Icons.grid_view,
    Icons.camera_alt,
    Icons.map,
    Icons.vibration
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(titulos[actual])),
        drawer: Drawer(
          child: ListView(children: [
            DrawerHeader(
              child: ValueListenableBuilder(
                valueListenable: puntos,
                builder: (_, p, __) => Text(
                    'EcoScan\n\n$p puntos\nInsignia: ${insignia(p)}',
                    style: const TextStyle(fontSize: 18)),
              ),
            ),
            for (var i = 0; i < titulos.length; i++)
              ListTile(
                leading: Icon(iconos[i]),
                title: Text(titulos[i]),
                selected: i == actual,
                onTap: () {
                  setState(() => actual = i);
                  Navigator.pop(context);
                },
              ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Cerrar sesión'),
              onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const Login()),
                  (_) => false),
            ),
          ]),
        ),
        body: const [Productos(), Camara(), MapaReciclaje(), Reto()][actual],
      );
}
