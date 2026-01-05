// voice_page.dart

import 'package:flutter/material.dart';
import 'package:intisave/services/apiservice.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';
import 'confirmation_page.dart';
import 'package:intisave/theme/app_colors.dart';

class VoicePage extends StatefulWidget {
  const VoicePage({super.key});

  @override
  State<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> {
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _recognizedText = "Presiona el micrófono y habla...";
  final apiService= ApiService();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  // No async; no guarda en BD
  Future<void> _procesarYConfirmar(String texto) async { 
    if (texto.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("El texto es muy corto")),
      );
      return; 
    }

    try {
      // 'await' ahora funciona porque la función es async
      final resultado = await apiService.procesarTransaccion(texto);
      // Quitamos el 'this.' (no es necesario en un State<...>)

      // ¡Éxito!
      print("Tipo: ${resultado.tipo}");
      print("Monto: ${resultado.monto}");
      print("Categoría: ${resultado.categoria}");
      print("Confianza: ${resultado.confianza}");

      // Si necesitas devolver algo en caso de éxito, puedes hacerlo aquí
      // return;  // opcional, ya que es void
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConfirmationPage(
            textoOriginal: texto,
            tipo: resultado.tipo,
            monto: resultado.monto,
            categoria: resultado.categoria,
            // Bonus: puedes pasar más datos si quieres
            confianza: resultado.confianza,
            respuestaIa: resultado.respuestaIa,
            sugerencias: resultado.sugerencias,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
    // No hace falta poner nada más: un Future<void> puede terminar sin return explícito
  }

  void _listen() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Permiso de micrófono denegado"),
          backgroundColor: Colors.black87, // neutro
        ),
      );
      return;
    }
    if (!_isListening) {
      final available = await _speech.initialize(
        onStatus: (val) => print("Estado: $val"),
        onError: (val) => print("Error: $val"),
        debugLogging: false,
      );
      

      if (available) {
        setState(() => _isListening = true);

        _speech.listen(
          onResult: (val) {
            setState(() {
              // agregar LLM y respuesta por voz
              // 1. recibir data en llm
              // 2. Prompt engenniering ( informacion que usara el llm)
              // 3. Creacion de jobs con base de datos
              // 4. transformacion de input a respuesta output ( entrenamiento LLM)
              _recognizedText = val.recognizedWords;

            });

            if (val.finalResult && val.recognizedWords.isNotEmpty) {
              _procesarYConfirmar(val.recognizedWords);
              setState(() => _isListening = false);
              _speech.stop();
            }
          },
          localeId: "es_PE",
          listenMode: stt.ListenMode.confirmation,
          partialResults: true,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No se pudo acceder al micrófono"),
            backgroundColor: Colors.black87, // neutro
          ),
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ingreso por voz"),
        backgroundColor: AppColors.intiGreen, // reemplazo del rojo
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            _recognizedText,
            style: const TextStyle(fontSize: 24, color: Colors.black54),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: _isListening ? AppColors.intiGreenDark : AppColors.intiGreen, // reemplazo del redAccent
        onPressed: _listen,
        child: Icon(_isListening ? Icons.mic_off : Icons.mic, size: 30),
      ),
    );
  }
}
