import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:p3_actividad3/main.dart';

void main() {
  test('promedioPor agrupa y ordena', () {
    final alumnos = [
      {'g': 'B', 'n': 80},
      {'g': 'A', 'n': 60},
      {'g': 'A', 'n': 70},
    ];
    expect(promedioPor(alumnos, 'g', 'n'), {'A': 65.0, 'B': 80.0});
  });

  test('nivel', () {
    expect([69, 70, 89, 90].map(nivel), ['Reprobado', 'Regular', 'Bueno', 'Excelente']);
  });

  testWidgets('carga el json y cambia de gráfica', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Graficas()));
    await tester.pumpAndSettle();
    expect(find.text('120 alumnos'), findsOneWidget);
    for (final tipo in ['Línea', 'Pastel', 'Dispersión', 'Radar', 'Barras']) {
      await tester.tap(find.text(tipo));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
