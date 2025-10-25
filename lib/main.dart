import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:kwentoko_app/firebase_options.dart';
import 'package:kwentoko_app/new_entry_screen.dart';

import 'package:kwentoko_app/splash_screen.dart';
import 'package:kwentoko_app/screens/login_screen.dart';
import 'package:kwentoko_app/screens/register_screen.dart';
import 'package:kwentoko_app/screens/home_screen.dart';
import 'package:kwentoko_app/profile_screen.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en_PH', null);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const KwentoKoApp());
}

class KwentoKoApp extends StatelessWidget {
  const KwentoKoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KwentoKo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.teal,
        fontFamily: 'Roboto',
        useMaterial3: true,
      ),
      // Always start with the splash screen
      home: SplashScreen(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/home': (context) => HomeScreen(),
        '/new-entry': (context) => NewEntryScreen(),
        '/profile': (context) => ProfileScreen(),
      },
    );
  }
}