// billetera_page.dart

import 'package:flutter/material.dart';
import 'package:intisave/db/firebase_helper.dart';
import 'package:intisave/theme/app_colors.dart';

class BilleteraPage extends StatefulWidget {
  const BilleteraPage({super.key});

  @override
  State<BilleteraPage> createState() => _BilleteraPageState();
}

class _BilleteraPageState extends State<BilleteraPage> {
  // === NUEVO: categorización basada en texto (copiada/adaptada de VoicePage) ===
  String _inferCategoriaDesdeDescripcion(String texto) {
    final t = texto.toLowerCase().trim();

    // Mapa de categorías (mismo espíritu que en VoicePage)
    const Map<String, String> categoriasMap = {
      // Transporte
      "taxi": "Transporte",
      "uber": "Transporte",
      "bus": "Transporte",
      "combi": "Transporte",
      "colectivo": "Transporte",
      "gasolina": "Transporte",
      "grifo": "Transporte",

      // Comida
      "almuerzo": "Comida",
      "desayuno": "Comida",
      "cena": "Comida",
      "sanguchito": "Comida",
      "hamburguesa": "Comida",
      "pollo a la brasa": "Comida",
      "pizza": "Comida",

      // Salud
      "medicina": "Salud",
      "doctor": "Salud",
      "farmacia": "Salud",

      // Vivienda / Servicios
      "alquiler": "Vivienda",
      "luz": "Vivienda",
      "agua": "Vivienda",
      "internet": "Servicios",
      "celular": "Servicios",

      // Educación
      "colegio": "Educación",
      "universidad": "Educación",
      "matrícula": "Educación",

      // Entretenimiento
      "cine": "Entretenimiento",
      "spotify": "Entretenimiento",
      "netflix": "Entretenimiento",

      // Ropa
      "pantalon": "Ropa",
      "pantalón": "Ropa",
      "camisa": "Ropa",
      "zapatillas": "Ropa",

      // Sueldo / ingresos (no aplica aquí, pero por si aparece en texto)
      "sueldo": "Sueldo",
      "me pagaron": "Sueldo",
      "pagaron": "Sueldo",
      "me depositaron": "Sueldo",
      "deposito": "Sueldo",

      // Regalo
      "regalo": "Regalo",
    };

    for (final entry in categoriasMap.entries) {
      if (t.contains(entry.key)) return entry.value;
    }

    // Si no detecta nada específico, dejamos "Yape" como categoría genérica del método de pago
    return "Yape";
  }

  // Muestra un diálogo para registrar el gasto de Yape
  void _mostrarDialogoYapear() {
    final montoController = TextEditingController();
    final descripcionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Realizar un Yapeo"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: montoController,
              decoration: const InputDecoration(labelText: "Monto (S/.)"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: descripcionController,
              decoration: const InputDecoration(labelText: "Descripción (ej: Pago taxi / almuerzo / a Juan)"),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7D2181), // Yape
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final monto = double.tryParse(montoController.text.replaceAll(',', '.')) ?? 0.0;
              final descripcion = descripcionController.text.trim();

              if (monto > 0 && descripcion.isNotEmpty) {
                try {
                  // === NUEVO: inferimos categoría desde la descripción ===
                  final categoria = _inferCategoriaDesdeDescripcion(descripcion);

                  // Siempre se registra como Gasto (pedido tuyo)
                  await FirestoreHelper.instance.registrarAhorro(
                    'Gasto',
                    categoria,
                    monto,
                    descripcion,
                  );

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("¡Yapeo registrado como Gasto ($categoria)!"),
                        backgroundColor: AppColors.intiGreenDark,
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Error: $e"),
                        backgroundColor: Colors.black87,
                      ),
                    );
                  }
                }
              }
            },
            child: const Text("Yapear"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Billeteras", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.intiGreen,
        elevation: 2,
      ),
      body: Center(
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/LogoYape.png', height: 72, fit: BoxFit.contain),
                const SizedBox(height: 16),
                const Text(
                  "Tu billetera Yape está vinculada.",
                  style: TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7D2181),
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  ),
                  onPressed: _mostrarDialogoYapear,
                  child: const Text(
                    "Yapear",
                    style: TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.intiGreen,
        onPressed: _mostrarDialogoYapear,
        child: const Icon(Icons.add),
      ),
    );
  }
}
