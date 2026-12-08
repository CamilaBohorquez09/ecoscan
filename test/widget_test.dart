import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecoscan/main.dart';

void main() {
  testWidgets('muestra la pantalla de inicio de sesion', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('EcoScan'), findsWidgets);
    expect(find.text('Usuario'), findsOneWidget);
    expect(find.text('Contraseña'), findsOneWidget);
  });

  testWidgets('permite ingresar con las credenciales locales', (tester) async {
    await tester.pumpWidget(const MyApp());

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'eco');
    await tester.enterText(campos.at(1), '1234');
    await tester.tap(find.text('Ingresar'));
    await tester.pumpAndSettle();

    expect(find.text('Productos'), findsOneWidget);
  });
}
