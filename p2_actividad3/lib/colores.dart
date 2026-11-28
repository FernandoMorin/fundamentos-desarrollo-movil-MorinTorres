import 'package:flutter/material.dart';

// Paleta
const azulNoche = Color(0xFF0B0F2E);
const azul = Color(0xFF0A3F7A);
const grisClaro = Color(0xFFF2F2F2);

extension ColoresTema on BuildContext {
  ColorScheme get tema => Theme.of(this).colorScheme;
}
