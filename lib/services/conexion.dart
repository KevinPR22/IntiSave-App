// models/transaction_input.dart
class TransactionInput {
  final String texto;

  TransactionInput({required this.texto});

  Map<String, dynamic> toJson() {
    return {
      "texto": texto,
    };
  }
}

// models/transaction_response.dart
class TransactionResponse {
  final String tipo;          // "gasto" | "ingreso"
  final double monto;
  final String categoria;
  final String textoOriginal;
  final String respuestaIa;
  final double confianza;
  final List<String>? sugerencias;

  TransactionResponse({
    required this.tipo,
    required this.monto,
    required this.categoria,
    required this.textoOriginal,
    required this.respuestaIa,
    required this.confianza,
    this.sugerencias,
  });

  factory TransactionResponse.fromJson(Map<String, dynamic> json) {
    return TransactionResponse(
      tipo: json["tipo"] as String,
      monto: (json["monto"] as num).toDouble(),
      categoria: json["categoria"] as String,
      textoOriginal: json["texto_original"] as String,
      respuestaIa: json["respuesta_ia"] as String,
      confianza: (json["confianza"] as num).toDouble(),
      sugerencias: json["sugerencias"] != null 
          ? List<String>.from(json["sugerencias"]) 
          : null,
    );
  }
}