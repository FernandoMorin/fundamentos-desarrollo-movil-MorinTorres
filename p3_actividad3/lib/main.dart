import 'dart:collection';
import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

typedef Alumno = Map<String, dynamic>;

void main() => runApp(
  const MaterialApp(
    title: 'Gráficas',
    debugShowCheckedModeBanner: false,
    home: Graficas(),
  ),
);

Future<List<Alumno>> cargarAlumnos() async {
  final texto = await rootBundle.loadString('assets/data.json');
  final alumnos = (jsonDecode(texto)['puntos'] as List).cast<Alumno>();
  for (final a in alumnos) {
    a['tareas_pct'] = 100 * a['tareas_entregadas'] / a['tareas_totales'];
  }
  return alumnos;
}

// Promedio de [campo] agrupado por [clave], ordenado por clave.
Map<dynamic, double> promedioPor(List<Alumno> alumnos, String clave, String campo) {
  final grupos = SplayTreeMap<dynamic, List<num>>();
  for (final a in alumnos) {
    (grupos[a[clave]] ??= []).add(a[campo]);
  }
  return grupos.map((k, v) => MapEntry(k, v.reduce((x, y) => x + y) / v.length));
}

String nivel(num calificacion) => calificacion < 70
    ? 'Reprobado'
    : calificacion < 80
    ? 'Regular'
    : calificacion < 90
    ? 'Bueno'
    : 'Excelente';

class Graficas extends StatefulWidget {
  const Graficas({super.key});

  @override
  State<Graficas> createState() => _GraficasState();
}

class _GraficasState extends State<Graficas> {
  final _alumnos = cargarAlumnos();
  int _tipo = 0;
  static const _tipos = ['Barras', 'Línea', 'Pastel', 'Dispersión', 'Radar'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calificaciones finales')),
      body: FutureBuilder(
        future: _alumnos,
        builder: (context, estado) {
          if (estado.hasError) {
            return const Center(child: Text('No se pudo leer assets/data.json'));
          }
          if (!estado.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final alumnos = estado.data!;
          final (titulo, grafica) = _grafica(alumnos);
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (var i = 0; i < _tipos.length; i++)
                      ChoiceChip(
                        label: Text(_tipos[i]),
                        selected: _tipo == i,
                        onSelected: (_) => setState(() => _tipo = i),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text('${alumnos.length} alumnos'),
                const SizedBox(height: 24),
                Expanded(child: grafica),
              ],
            ),
          );
        },
      ),
    );
  }

  (String, Widget) _grafica(List<Alumno> alumnos) {
    switch (_tipo) {
      case 0:
        final porGrupo = promedioPor(alumnos, 'categoria', 'total').entries.toList();
        return (
          'Calificación promedio por grupo',
          BarChart(
            BarChartData(
              minY: 0,
              maxY: 100,
              titlesData: _ejes((i) => '${porGrupo[i].key}'.replaceFirst('Grupo ', '')),
              barGroups: [
                for (var i = 0; i < porGrupo.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: porGrupo[i].value,
                        width: 22,
                        color: Colors.indigo,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      case 1:
        final porEdad = promedioPor(alumnos, 'edad', 'total');
        return (
          'Calificación promedio por edad',
          LineChart(
            LineChartData(
              minY: 60,
              maxY: 100,
              titlesData: _ejes((edad) => '$edad años'),
              lineBarsData: [
                LineChartBarData(
                  spots: [
                    for (final e in porEdad.entries)
                      FlSpot((e.key as int).toDouble(), e.value),
                  ],
                  isCurved: true,
                  barWidth: 3,
                  color: Colors.indigo,
                ),
              ],
            ),
          ),
        );
      case 2:
        const colores = {
          'Reprobado': Colors.red,
          'Regular': Colors.orange,
          'Bueno': Colors.blue,
          'Excelente': Colors.green,
        };
        final conteo = {for (final n in colores.keys) n: 0};
        for (final a in alumnos) {
          conteo[nivel(a['total'])] = conteo[nivel(a['total'])]! + 1;
        }
        return (
          'Alumnos por nivel de desempeño',
          PieChart(
            PieChartData(
              centerSpaceRadius: 30,
              sections: [
                for (final e in conteo.entries)
                  PieChartSectionData(
                    value: e.value.toDouble(),
                    title: '${e.key}\n${e.value}',
                    color: colores[e.key],
                    radius: 110,
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        );
      case 3:
        return (
          'Asistencia (%) vs calificación',
          ScatterChart(
            ScatterChartData(
              minX: 50,
              maxX: 100,
              minY: 50,
              maxY: 100,
              titlesData: _ejes((v) => '$v', intervalo: 10),
              scatterSpots: [
                for (final a in alumnos)
                  ScatterSpot(
                    (a['asistencia'] as num).toDouble(),
                    (a['total'] as num).toDouble(),
                    dotPainter: FlDotCirclePainter(radius: 4, color: Colors.teal),
                  ),
              ],
            ),
          ),
        );
      default:
        const indicadores = {
          'Calificación': 'total',
          'Asistencia': 'asistencia',
          'Tareas (%)': 'tareas_pct',
        };
        const colores = {'F': Colors.pink, 'M': Colors.blue};
        RadarDataSet conjunto(Color color, List<double> valores) => RadarDataSet(
          fillColor: color.withValues(alpha: 0.25),
          borderColor: color,
          dataEntries: [for (final v in valores) RadarEntry(value: v)],
        );
        return (
          'Mujeres (rosa) vs hombres (azul)',
          RadarChart(
            RadarChartData(
              tickCount: 4,
              getTitle: (i, _) => RadarChartTitle(text: indicadores.keys.elementAt(i)),
              dataSets: [
                for (final g in colores.entries)
                  conjunto(g.value, [
                    for (final campo in indicadores.values)
                      promedioPor(alumnos, 'genero', campo)[g.key]!,
                  ]),
                // Ancla invisible en 0 para que la escala no arranque en el valor mínimo.
                conjunto(Colors.transparent, [0, 0, 0]),
              ],
            ),
          ),
        );
    }
  }

  FlTitlesData _ejes(String Function(int) etiqueta, {double intervalo = 1}) {
    return FlTitlesData(
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      leftTitles: const AxisTitles(
        sideTitles: SideTitles(showTitles: true, reservedSize: 36, interval: 10),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: intervalo,
          getTitlesWidget: (v, meta) => Text(etiqueta(v.toInt())),
        ),
      ),
    );
  }
}
