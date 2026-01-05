import 'package:flutter/material.dart';
import '../db/firebase_helper.dart';
import 'package:intisave/theme/app_colors.dart';

class ManualPage extends StatefulWidget {
  const ManualPage({super.key});

  @override
  State<ManualPage> createState() => _ManualPageState();
}

class _ManualPageState extends State<ManualPage> {
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();
  String? _categoriaSeleccionada;
  String _tipo = "Gasto";
  bool _isLoading = false;


  final List<String> categoriasGasto = [
    "Comida", "Transporte", "Salud", "Limpieza", "Educación",
    "Entretenimiento", "Ropa", "Servicios", "Vivienda", "Otros"
  ];
  final List<String> categoriasIngreso = ["Sueldo", "Regalo", "Otros"];

  Future<void> _guardarRegistro() async {
    if (_montoController.text.isEmpty || _categoriaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Debe ingresar monto y categoría"),
          backgroundColor: Colors.black87,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirestoreHelper.instance.registrarAhorro(
        _tipo,
        _categoriaSeleccionada!,
        double.parse(_montoController.text),
        _descripcionController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("$_tipo registrado correctamente"),
            backgroundColor: AppColors.intiGreenDark,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al guardar: $e"),
            backgroundColor: Colors.black87,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categorias = _tipo == "Ingreso" ? categoriasIngreso : categoriasGasto;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Registro Manual"),
        backgroundColor: AppColors.intiGreen,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: _tipo,
              decoration: InputDecoration(
                labelText: "Tipo",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.intiGreen),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: ["Ingreso", "Gasto"]
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _tipo = value!;
                  _categoriaSeleccionada = null;
                });
              },
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _montoController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Monto",
                prefixIcon: const Icon(Icons.monetization_on, color: AppColors.intiGreen),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.intiGreen),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _categoriaSeleccionada,
              decoration: InputDecoration(
                labelText: "Categoría",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.intiGreen),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: categorias
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (value) {
                setState(() => _categoriaSeleccionada = value);
              },
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _descripcionController,
              decoration: InputDecoration(
                labelText: "Descripción",
                prefixIcon: const Icon(Icons.description, color: AppColors.intiGreen),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.intiGreen),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _isLoading
                ? const CircularProgressIndicator(color: AppColors.intiGreenDark)
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.intiGreen,
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                    ),
                    onPressed: _guardarRegistro,
                    child: const Text(
                      "Guardar",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
