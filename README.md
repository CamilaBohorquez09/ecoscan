# EcoScan

Aplicación Flutter para fomentar el reciclaje responsable. Permite consultar
productos, clasificar residuos fotografiados, ver puntos de reciclaje cercanos
y completar retos ecológicos.

Este proyecto busca ayudar a separar correctamente los residuos reciclables de
los desechos comunes y contribuir al cuidado del medio ambiente.

## Funciones

- Captura y organiza residuos por nombre, material y acción de las 3R.
- Muestra puntos de reciclaje cercanos en un mapa de OpenStreetMap. Requiere
  conexión a internet y permiso de ubicación; la disponibilidad depende de los
  datos registrados en OpenStreetMap.
- Consulta productos de Open Food Facts y filtra por nombre, material y acción
  recomendada de las 3R.
- Inicio de sesión local de demostración: usuario `eco`, contraseña `1234`.

## Ejecutar

```shell
flutter pub get
flutter run
```

Para escoger una plataforma concreta, por ejemplo Chrome, usa
`flutter run -d chrome`.

## Crear APK Android

```shell
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. El proyecto
usa firma de depuración para facilitar pruebas; configura una firma de
publicación antes de distribuirlo en una tienda.
