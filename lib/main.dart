import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_valentine_app/data/bluetooth_service.dart';
import 'package:my_valentine_app/bloc/connection/connection_bloc.dart';
import 'package:my_valentine_app/bloc/love/love_bloc.dart';
import 'package:my_valentine_app/ui/pages/homepage.dart';
import 'package:my_valentine_app/ui/pages/heartpage.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final bluetoothService = BluetoothService();

    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectionBloc>(
          create: (_) => ConnectionBloc(bluetoothService: bluetoothService),
        ),
        BlocProvider<LoveBloc>(
          create: (_) => LoveBloc(bluetoothService: bluetoothService),
        ),
      ],
      child: MaterialApp(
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
      ),
    );
  }
}
