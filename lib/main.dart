import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_option.dart';
import 'package:intisave/pages/auth_gate.dart';
import 'package:intisave/theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IntiSave',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.intiGreen,
          primary: AppColors.intiGreen,
          secondary: AppColors.intiGreenDark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}