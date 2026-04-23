import 'package:flutter/material.dart';
import 'loading.dart';
import 'login.dart';
import 'signup.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FactoryBridge',
      theme: ThemeData(useMaterial3: true),
      initialRoute: LoadingScreen.routeName,
      routes: {
        LoadingScreen.routeName: (_) => const LoadingScreen(),
        SignupScreen.routeName: (_) => const SignupScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
      },
    );
  }
}
