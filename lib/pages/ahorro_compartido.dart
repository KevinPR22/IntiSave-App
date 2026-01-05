import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intisave/db/firebase_helper.dart';
import 'package:intisave/pages/grupo_detalle_page.dart';
import 'package:intisave/theme/app_colors.dart';


class AhorroCompartidoPage extends StatefulWidget {
  const AhorroCompartidoPage({super.key});

  @override
  State<AhorroCompartidoPage> createState() => _AhorroCompartidoPageState();
}

class _AhorroCompartidoPageState extends State<AhorroCompartidoPage> {
  void _mostrarDialogoCrearGrupo() {
    final nombreController = TextEditingController();
    final metaController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Nuevo Grupo de Ahorro"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(labelText: "Nombre del objetivo"),
            ),
            TextField(
              controller: metaController,
              decoration: const InputDecoration(labelText: "Meta (S/.)"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.intiGreen,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final nombre = nombreController.text.trim();
              final meta = double.tryParse(metaController.text) ?? 0.0;
              if (nombre.isNotEmpty && meta > 0) {
                await FirestoreHelper.instance.crearGrupoAhorro(nombre, meta);
                Navigator.pop(context);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Grupo creado"),
                    backgroundColor: AppColors.intiGreen,
                  ),
                );
              }
            },
            child: const Text("Crear"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Ahorro Compartido", style: TextStyle(color: Colors.white)),
          backgroundColor: AppColors.intiGreen,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.group), text: "Mis Grupos"),
              Tab(icon: Icon(Icons.mail), text: "Invitaciones"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            VistaGrupos(),
            VistaInvitaciones(),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _mostrarDialogoCrearGrupo,
          backgroundColor: AppColors.intiGreen,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

// ------- Vista: Mis Grupos -------
class VistaGrupos extends StatelessWidget {
  const VistaGrupos({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirestoreHelper.instance.getMisGruposAhorro(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.intiGreenDark),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No perteneces a ningún grupo de ahorro.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        final grupos = snapshot.data!.docs;

        return ListView.builder(
          itemCount: grupos.length,
          itemBuilder: (context, index) {
            final grupoData = grupos[index].data() as Map<String, dynamic>;

            final nombre = (grupoData['nombre'] as String?) ?? 'Grupo sin nombre';
            final saldo = (grupoData['saldoActual'] as num?)?.toDouble() ?? 0.0;
            final meta  = (grupoData['meta'] as num?)?.toDouble() ?? 0.0;
            final progreso = meta > 0 ? (saldo / meta).clamp(0.0, 1.0) : 0.0;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                title: Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text("S/. ${saldo.toStringAsFixed(2)} de S/. ${meta.toStringAsFixed(2)}"),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: progreso,
                      backgroundColor: Colors.grey.shade300,
                      color: AppColors.intiGreen,
                      minHeight: 8,
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GrupoDetallePage(grupoId: grupos[index].id),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}

// ------- Vista: Invitaciones -------
class VistaInvitaciones extends StatelessWidget {
  const VistaInvitaciones({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirestoreHelper.instance.getMisInvitaciones(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.intiGreenDark),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              "No tienes invitaciones pendientes.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        final invitaciones = snapshot.data!.docs;

        return ListView.builder(
          itemCount: invitaciones.length,
          itemBuilder: (context, index) {
            final invitacion = invitaciones[index].data() as Map<String, dynamic>;
            final invitacionId = invitaciones[index].id;

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: (invitacion['remitenteNombre'] as String?) ?? 'Alguien',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        children: [
                          const TextSpan(
                            text: " te invitó a unirte a ",
                            style: TextStyle(fontWeight: FontWeight.normal),
                          ),
                          TextSpan(
                            text: (invitacion['nombreGrupo'] as String?) ?? 'un grupo',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => FirestoreHelper.instance.rechazarInvitacion(invitacionId),
                          child: const Text("Rechazar"),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.intiGreen,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () => FirestoreHelper.instance.aceptarInvitacion(
                            invitacionId,
                            invitacion['grupoId'],
                          ),
                          child: const Text("Aceptar"),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
