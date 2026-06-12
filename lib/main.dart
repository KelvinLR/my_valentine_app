import 'package:flutter/material.dart';
import 'package:my_valentine_app/ui/pages/homepage.dart';
import 'package:my_valentine_app/ui/pages/heartpage.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Color(0xFF002627),
        fontFamily: 'Quicksand',
      ),
      routes: {
        '/home': (context) => HomePage(),
        '/heart': (context) => HeartPage(),
      },
      initialRoute: '/heart',
    );
  }
}
