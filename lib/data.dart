import 'package:flutter/material.dart';

// Puntos del usuario y residuos registrados (se guardan mientras la app está abierta)
final puntos = ValueNotifier<int>(0);
final residuos = <({String ruta, String tipo, String nombre, String accion})>[];

const acciones3R = ['Reducir', 'Reutilizar', 'Reciclar'];

// Colores de referencia: ajústalos a la norma de tu ciudad
const contenedores = <String, (Color, String)>{
  'Plástico': (Colors.blue, 'Enjuaga y aplasta el envase.'),
  'Papel y cartón': (Colors.grey, 'Debe estar limpio y seco.'),
  'Vidrio': (Colors.teal, 'Sin tapa y sin romper.'),
  'Metal': (Colors.amber, 'Enjuaga las latas.'),
  'Orgánico': (Colors.green, 'Úsalo para compost.'),
};

String insignia(int p) => p >= 100
    ? 'Guardián del planeta'
    : p >= 50
        ? 'Reciclador'
        : 'Semilla';
