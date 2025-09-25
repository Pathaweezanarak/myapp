import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:my_app/firebase_options.dart';      // ชื่อแพ็กเกจต้องตรงกับ pubspec.yaml
import 'package:my_app/screen/onboarding_screen.dart';
import 'package:my_app/screen/login_screen.dart';
import 'package:my_app/screen/navbar_screen.dart';

Future<void> main() async {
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
      debugShowCheckedModeBanner: false,
      title: 'Flutter demo app.',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6D28D9)),
        useMaterial3: true,
      ),
      home: const _RootGate(),
    );
  }
}

class _RootGate extends StatefulWidget {
  const _RootGate({super.key});
  @override
  State<_RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<_RootGate> {
  static const _kOnboardingSeen = 'onboarding_seen_v1';

  Future<bool> _seen() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kOnboardingSeen) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _seen(),
      builder: (context, seenSnap) {
        if (!seenSnap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!seenSnap.data!) {
          return const OnboardingScreen();
        }
        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, authSnap) {
            if (authSnap.connectionState != ConnectionState.active) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            return authSnap.data == null ? const LoginScreen() : const NavbarScreen();
          },
        );
      },
    );
  }
}
