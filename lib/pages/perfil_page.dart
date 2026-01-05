// perfil_page.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intisave/db/firebase_helper.dart'; // Asegúrate de que la ruta sea correcta
import 'package:intisave/theme/app_colors.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  // Función para cerrar la sesión del usuario
  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      // El AuthGate redirige automáticamente al login.
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error al cerrar sesión: $e"),
          backgroundColor: Colors.black87, // tono neutro para no romper la armonía
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Obtenemos el usuario actual
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Mi Perfil",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppColors.intiGreen,
        elevation: 2,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.person_pin_circle,
                size: 100,
                color: AppColors.intiGreen,
              ),
              const SizedBox(height: 20),

              // Nombre del usuario
              FutureBuilder<String?>(
                future: FirestoreHelper.instance.getNombreUsuario(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator(color: AppColors.intiGreenDark);
                  }
                  return Text(
                    snapshot.data ?? 'Usuario',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),

              // Correo electrónico del usuario
              Text(
                currentUser?.email ?? 'No hay correo electrónico',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const Spacer(),

              // Botón de cierre de sesión
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.intiGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                ),
                onPressed: () => _signOut(context),
                icon: const Icon(Icons.logout),
                label: const Text(
                  "Cerrar Sesión",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
