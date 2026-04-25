import 'package:flutter/material.dart';
import 'loading.dart';
import 'login.dart';
import 'signup.dart';
import 'selectusr.dart';
import 'user_profile_form.dart';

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
        SelectUserScreen.routeName: (_) => const SelectUserScreen(),
        SignupScreen.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return SignupScreen(selectedUserType: args);
        },
        LoginScreen.routeName: (_) => const LoginScreen(),
        UserProfileForm.routeName: (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          return UserProfileForm(userType: args ?? 'brand');
        },
      },
    );
  }
}
