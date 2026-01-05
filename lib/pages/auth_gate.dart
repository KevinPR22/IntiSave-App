// auth_gate.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intisave/pages/login_page.dart';
import 'package:intisave/navigation_wraper.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Si el snapshot aún está cargando, muestra un loader
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        // Si el usuario ha iniciado sesión (hay datos en el snapshot)
        if (snapshot.hasData) {
          return const NavigationWrapper(); // Muestra la app principal
        }

        // Si no hay sesión
        return const LoginPage(); // Muestra la pantalla de login
      },
    );
  }
}