// confirmation_page.dart

import 'package:flutter/material.dart';
import 'package:intisave/db/firebase_helper.dart';
import 'manualpage.dart';
import 'package:flutter_tts/flutter_tts.dart';

class ConfirmationPage extends StatefulWidget {
  final String textoOriginal;
  final String tipo;
  final double monto;
  final String categoria;
  final String respuestaIa;
  final double confianza;
  final List<String>? sugerencias;

  const ConfirmationPage({
    super.key,
    required this.textoOriginal,
    required this.tipo,
    required this.monto,
    required this.categoria,
    required this.respuestaIa,
    required this.confianza,
    this.sugerencias,
  });

  @override
  State<ConfirmationPage> createState() => _ConfirmationPageState();
}

class _ConfirmationPageState extends State<ConfirmationPage> {
  late FlutterTts flutterTts;
  bool isSpeaking = false;

  static const intiGreen = Color(0xFF2ECC71);
  static const intiGreenDark = Color(0xFF27AE60);

  @override
  void initState() {
    super.initState();
    _initTts();
    // Leer automáticamente al entrar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speakSummary();
    });
  }

  Future<void> _initTts() async {
    flutterTts = FlutterTts();

    // Configuración perfecta para Perú / Español
    await flutterTts.setLanguage("es-PE"); // o "es-ES" si no hay voz peruana
    await flutterTts.setSpeechRate(0.5);     // Natural y claro
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);

    // Opcional: detectar cuando termina de hablar
    flutterTts.setCompletionHandler(() {
      setState(() => isSpeaking = false);
    });
  }

  Future<void> _speakSummary() async {
    if (isSpeaking) await flutterTts.stop();

    String textoParaLeer = """
Detecté un ${widget.tipo.toLowerCase()} de ${widget.monto.toStringAsFixed(0)} soles en ${widget.categoria}.

${widget.respuestaIa}

""";

    if (widget.sugerencias != null && widget.sugerencias!.isNotEmpty) {
      textoParaLeer += "Sugerencias: ${widget.sugerencias!.join('. ')}.";
    }

    textoParaLeer += " ¿Confirmas este registro?";

    setState(() => isSpeaking = true);
    await flutterTts.speak(textoParaLeer);
  }

  Future<void> _stopSpeaking() async {
    await flutterTts.stop();
    setState(() => isSpeaking = false);
  }

  // Tu función de guardar (sin cambios)
  Future<void> _confirmarYGuardar(BuildContext context) async {
    await _stopSpeaking(); // Detiene voz antes de salir
    try {
      await FirestoreHelper.instance.registrarAhorro(
        widget.tipo,
        widget.categoria,
        widget.monto,
        widget.textoOriginal,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Registro guardado correctamente"),
            backgroundColor: intiGreenDark,
          ),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error al guardar: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool esGasto = widget.tipo == "Gasto";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Confirmar Registro"),
        backgroundColor: intiGreen,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: Icon(isSpeaking ? Icons.volume_up : Icons.volume_off),
            onPressed: isSpeaking ? _stopSpeaking : _speakSummary,
            tooltip: isSpeaking ? "Silenciar" : "Volver a escuchar",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "\"${widget.textoOriginal}\"",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 24),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildInfoRow(
                      icon: esGasto ? Icons.arrow_downward : Icons.arrow_upward,
                      label: "Tipo",
                      value: widget.tipo,
                      color: esGasto ? Colors.redAccent : intiGreenDark,
                    ),
                    const Divider(),
                    _buildInfoRow(
                      icon: Icons.monetization_on,
                      label: "Monto",
                      value: "S/. ${widget.monto.toStringAsFixed(2)}",
                      color: intiGreenDark,
                    ),
                    const Divider(),
                    _buildInfoRow(
                      icon: Icons.category,
                      label: "Categoría",
                      value: widget.categoria,
                      color: Colors.black87,
                    ),
                  ],
                ),
              ),
            ),

            // Sugerencias si existen
            if (widget.sugerencias != null && widget.sugerencias!.isNotEmpty) ...[
              const SizedBox(height: 20),
              const Text("Sugerencias de la IA:", style: TextStyle(fontWeight: FontWeight.bold)),
              ...widget.sugerencias!.map((s) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text("• $s", style: const TextStyle(fontSize: 15)),
              )),
            ],

            const Spacer(),

            // Botón grande de confirmar
            ElevatedButton.icon(
              icon: const Icon(Icons.check_circle, color: Colors.white),
              label: const Text("Confirmar y Guardar", style: TextStyle(color: Colors.white, fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: intiGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _confirmarYGuardar(context),
            ),
            const SizedBox(height: 12),

            OutlinedButton.icon(
              icon: const Icon(Icons.mic, color: intiGreen),
              label: const Text("Intentar de Nuevo por Voz", style: TextStyle(color: intiGreen)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: intiGreen)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: 12),

            OutlinedButton.icon(
              icon: const Icon(Icons.edit, color: intiGreen),
              label: const Text("Corregir Manualmente", style: TextStyle(color: intiGreen)),
              style: OutlinedButton.styleFrom(side: const BorderSide(color: intiGreen)),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const ManualPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 16),
          Text("$label:", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}