// gastos_categoria_chart.dart
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class GastosCategoriaChart extends StatelessWidget {
  // El widget recibirá el mapa de datos ya procesado
  final Map<String, double> datosPorCategoria;

  const GastosCategoriaChart({super.key, required this.datosPorCategoria});

  // Lista de colores predefinidos para las categorías
  static const List<Color> _colores = [
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.green,
    Colors.red,
    Colors.teal,
    Colors.pink,
  ];

  @override
  Widget build(BuildContext context) {
    // Si no hay datos, muestra un mensaje
    if (datosPorCategoria.isEmpty) {
      return const Center(
        child: Text("No hay datos de gastos para mostrar."),
      );
    }

    // Calcula el total para poder sacar porcentajes
    final double totalGastos = datosPorCategoria.values.reduce((sum, item) => sum + item);

    return AspectRatio(
      aspectRatio: 1.5, // Ajusta la proporción del gráfico
      child: PieChart(
        PieChartData(
          sectionsSpace: 2, // Espacio entre las secciones
          centerSpaceRadius: 40,
          sections: _generarSecciones(totalGastos), // Llama a la función que crea las "rebanadas"
        ),
      ),
    );
  }

  List<PieChartSectionData> _generarSecciones(double totalGastos) {
    int colorIndex = 0;
    // Convierte el mapa de datos en una lista de widgets de sección para el gráfico
    return datosPorCategoria.entries.map((entry) {
      final porcentaje = (entry.value / totalGastos) * 100;
      final colorActual = _colores[colorIndex % _colores.length]; // Cicla a través de los colores
      colorIndex++;

      return PieChartSectionData(
        color: colorActual,
        value: entry.value,
        title: '${porcentaje.toStringAsFixed(1)}%', // Muestra el porcentaje
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black, blurRadius: 2)], // Sombra para mejorar legibilidad
        ),
      );
    }).toList();
  }
}