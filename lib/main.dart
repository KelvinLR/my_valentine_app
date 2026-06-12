import 'package:flutter/material.dart';
import 'package:my_valentine_app/ui/pages/homepage.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
      theme: ThemeData(
        primaryColor: Color(0xFF002627),
        fontFamily: 'Quicksand',
      ),
    );
  }
}
