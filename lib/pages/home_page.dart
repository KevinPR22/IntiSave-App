// home_page.dart (versión final, correcta y en tiempo real)

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intisave/db/firebase_helper.dart'; // Asegúrate que esta ruta es correcta
import 'package:intisave/pages/manualpage.dart';
import 'package:intisave/pages/voice_page.dart';
import 'package:intisave/pages/gastos_categoria_chart.dart';
import 'package:intisave/theme/app_colors.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Colores institucionales
  static const intiGreen = Color(0xFF2ECC71);
  static const intiGreenDark = Color(0xFF27AE60);

  void _mostrarOpciones(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Agregar Movimiento"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.intiGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ManualPage()));
              },
              icon: const Icon(Icons.edit),
              label: const Text("Ingreso manual"),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.intiGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const VoicePage()));
              },
              icon: const Icon(Icons.mic),
              label: const Text("Ingreso por voz"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.intiGreen,
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset('assets/LogoIntiSave.jpg', height: 48),
            const SizedBox(width: 10),
            Expanded(
              child: FutureBuilder<String?>(
                future: FirestoreHelper.instance.getNombreUsuario(),
                builder: (context, snapshot) {
                  final nombre = snapshot.data ?? '...';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Bienvenido",
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      Text(
                        nombre,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Text(
                        "Habla con tu dinero",
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreHelper.instance.getAhorrosStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.intiGreenDark),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "Aún no tienes movimientos. ¡Registra uno!",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final movimientos = snapshot.data!.docs;
          double ingresos = 0.0, gastos = 0.0;
          final Map<String, double> gastosPorCategoria = {};

          for (var doc in movimientos) {
            final data = doc.data() as Map<String, dynamic>;
            final monto = (data['monto'] as num).toDouble();
            if (data['tipo'] == 'Ingreso') {
              ingresos += monto;
            } else {
              gastos += monto;
              final categoria = data['categoria'] as String;
              gastosPorCategoria.update(
                categoria,
                (v) => v + monto,
                ifAbsent: () => monto,
              );
            }
          }
          final double saldo = ingresos - gastos;
          final ultimosMovimientos = movimientos.take(5).toList();

          // Leyenda del gráfico
          Widget buildLegendWidget() {
            const List<Color> colores = [
              Colors.blue,
              Colors.orange,
              Colors.purple,
              Colors.green,
              Colors.teal,
              Colors.pink,
              Colors.indigo
            ];
            int colorIndex = 0;
            final legendItems = gastosPorCategoria.entries.map((entry) {
              final colorActual = colores[colorIndex % colores.length];
              colorIndex++;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colorActual,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      entry.key,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    Text(
                      "S/. ${entry.value.toStringAsFixed(2)}",
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              );
            }).toList();
            return Column(children: legendItems);
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Tarjeta de balance
                  Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.intiGreen,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Balance S/.",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          "S/. ${saldo.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 28,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 25),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Column(
                              children: [
                                const Text("Ingresos",
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 16)),
                                Text(
                                  "S/. ${ingresos.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              ],
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: Colors.white38,
                            ),
                            Column(
                              children: [
                                const Text("Gastos",
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 16)),
                                Text(
                                  "S/. ${gastos.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  if (gastosPorCategoria.isNotEmpty) ...[
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Distribución de Gastos",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.intiGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            GastosCategoriaChart(
                                datosPorCategoria: gastosPorCategoria),
                            const SizedBox(height: 20),
                            buildLegendWidget(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Últimos movimientos",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.intiGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  Column(
                    children: ultimosMovimientos.map((doc) {
                      final mov = doc.data() as Map<String, dynamic>;
                      final bool esIngreso = mov['tipo'] == 'Ingreso';

                      final Color iconColor =
                          esIngreso ? AppColors.intiGreen : Colors.grey.shade700;
                      final Color amountColor =
                          esIngreso ? AppColors.intiGreenDark : Colors.grey.shade800;

                      return Card(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 3,
                        child: ListTile(
                          leading: Icon(
                            esIngreso
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: iconColor,
                          ),
                          title: Text(
                            mov['categoria'],
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            mov['descripcion'] ?? '',
                            style: const TextStyle(color: Colors.black54),
                          ),
                          trailing: Text(
                            "S/. ${mov['monto'].toStringAsFixed(2)}",
                            style: TextStyle(
                              color: amountColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.intiGreen,
        onPressed: () => _mostrarOpciones(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
