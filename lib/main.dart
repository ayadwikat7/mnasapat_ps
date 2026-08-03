import 'package:flutter/material.dart';

import 'package:mnaspat_ps/screens/login/login_screen.dart';

void main() {
  runApp(const MnaspatPsApp());
}

class MnaspatPsApp extends StatelessWidget {
  const MnaspatPsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مناسبات فلسطين',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Arial',
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}