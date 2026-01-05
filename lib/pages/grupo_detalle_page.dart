// grupo_detalle_page.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:intisave/db/firebase_helper.dart'; // Asegúrate que la ruta sea correcta
import 'package:intisave/theme/app_colors.dart';


class GrupoDetallePage extends StatefulWidget {
  final String grupoId;

  const GrupoDetallePage({super.key, required this.grupoId});

  @override
  State<GrupoDetallePage> createState() => _GrupoDetallePageState();
}

class _GrupoDetallePageState extends State<GrupoDetallePage> {

  // Diálogo para agregar un nuevo ahorro al grupo
  void _mostrarDialogoAgregarAhorro(String nombreGrupo) {
    final montoController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Aportar a \"$nombreGrupo\""),
        content: TextField(
          controller: montoController,
          decoration: const InputDecoration(labelText: "Monto a aportar (S/.)"),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.intiGreen),
            onPressed: () async {
              final monto = double.tryParse(montoController.text) ?? 0.0;
              if (monto > 0) {
                await FirestoreHelper.instance.agregarAhorroGrupo(widget.grupoId, monto);
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Aporte registrado"),
                      backgroundColor: AppColors.intiGreenDark,
                    ),
                  );
                }
              }
            },
            child: const Text("Aportar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Diálogo para invitar un nuevo miembro
  void _mostrarDialogoInvitar(String nombreGrupo) {
    final correoController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Invitar a \"$nombreGrupo\""),
        content: TextField(
          controller: correoController,
          decoration: const InputDecoration(labelText: "Correo del amigo"),
          keyboardType: TextInputType.emailAddress,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.intiGreen),
            onPressed: () async {
              final correo = correoController.text.trim();
              if (correo.isNotEmpty) {
                await FirestoreHelper.instance.enviarInvitacion(widget.grupoId, nombreGrupo, correo);
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("¡Invitación enviada!"),
                      backgroundColor: AppColors.intiGreenDark,
                    ),
                  );
                }
              }
            },
            child: const Text("Invitar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirestoreHelper.instance.getGrupoDetalleStream(widget.grupoId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.intiGreenDark)),
          );
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(body: Center(child: Text("Grupo no encontrado.")));
        }

        final grupo = snapshot.data!.data() as Map<String, dynamic>;
        final nombreGrupo = grupo['nombre'];
        final saldo = (grupo['saldoActual'] as num).toDouble();
        final meta = (grupo['meta'] as num).toDouble();
        final progreso = meta > 0 ? (saldo / meta).clamp(0.0, 1.0) : 0.0;

        return Scaffold(
          appBar: AppBar(
            title: Text(nombreGrupo, style: const TextStyle(color: Colors.white)),
            backgroundColor: AppColors.intiGreen,
          ),
          body: Column(
            children: [
              // 1. Tarjeta de Progreso
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        "S/. ${saldo.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: AppColors.intiGreen,
                        ),
                      ),
                      Text(
                        "de S/. ${meta.toStringAsFixed(2)}",
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: progreso,
                        minHeight: 10,
                        backgroundColor: Colors.grey.shade300,
                        color: AppColors.intiGreen,
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Botones de Acción
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.intiGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => _mostrarDialogoAgregarAhorro(nombreGrupo),
                        icon: const Icon(Icons.add),
                        label: const Text("Aportar"),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.intiGreen),
                          foregroundColor: AppColors.intiGreen,
                        ),
                        onPressed: () => _mostrarDialogoInvitar(nombreGrupo),
                        icon: const Icon(Icons.person_add),
                        label: const Text("Invitar"),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 32),

              const Text(
                "Últimos Aportes",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              // 3. Lista de Transacciones
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirestoreHelper.instance.getGrupoTransaccionesStream(widget.grupoId),
                  builder: (context, transSnapshot) {
                    if (transSnapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: AppColors.intiGreenDark));
                    }
                    if (!transSnapshot.hasData || transSnapshot.data!.docs.isEmpty) {
                      return const Center(child: Text("Aún no hay aportes."));
                    }
                    final transacciones = transSnapshot.data!.docs;
                    return ListView.builder(
                      itemCount: transacciones.length,
                      itemBuilder: (context, index) {
                        final t = transacciones[index].data() as Map<String, dynamic>;
                        final fecha = (t['fecha'] as Timestamp).toDate();
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppColors.intiGreen.withOpacity(0.15),
                            child: Text(
                              (t['usuarioNombre'] as String).isNotEmpty
                                  ? (t['usuarioNombre'] as String)[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(color: AppColors.intiGreenDark, fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text("${t['usuarioNombre']} aportó"),
                          subtitle: Text(DateFormat('dd/MM/yyyy, hh:mm a').format(fecha)),
                          trailing: Text(
                            "S/. ${(t['monto'] as num).toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.intiGreenDark,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
