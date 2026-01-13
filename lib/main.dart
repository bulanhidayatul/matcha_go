import 'package:flutter/material.dart';
import 'splash.dart';
import 'login.dart';
import 'beranda.dart';

void main() {
  runApp(const MatchaGoApp());
}

class MatchaGoApp extends StatelessWidget {
  const MatchaGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MatchaGo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        primaryColor: Colors.green,
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => SplashScreen(),
        '/login': (context) => LoginPage(),
        '/beranda': (context) => BerandaPage(),
      },
    );
  }
}
