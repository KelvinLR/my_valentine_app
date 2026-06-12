import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_valentine_app/bloc/connection/connection_bloc.dart';
import 'package:my_valentine_app/bloc/love/love_bloc.dart';
import 'package:my_valentine_app/ui/components/heart_rain_overlay.dart';
import 'package:my_valentine_app/ui/components/lovedialog.dart';
import 'package:my_valentine_app/ui/components/photocard.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.sizeOf(context).width;
    double deviceHeight = MediaQuery.sizeOf(context).height;

    return MultiBlocListener(
      listeners: [
        // If Bluetooth disconnects, go back to connection screen
        BlocListener<ConnectionBloc, ConnectionState>(
          listener: (context, state) {
            if (state is ConnectionDisconnected || state is ConnectionInitial) {
              Navigator.pushReplacementNamed(context, '/heart');
            }
          },
        ),
      ],
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/background.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      left: deviceWidth * (16 / 390),
                      right: deviceWidth * (16 / 390),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Nossas memórias",
                          style: TextStyle(
                            color: Color(0xFF002627),
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          width: deviceWidth * (40 / 428),
                          height: deviceWidth * (40 / 428),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(85, 152, 165, 127),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.photo_album_outlined,
                              color: Color.fromARGB(255, 105, 114, 87),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: deviceHeight * (12 / 922)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      PhotoCard(
                        message: "primeiro date",
                        imagePath: "assets/images/pic1.png",
                      ),
                      PhotoCard(
                        message: "vivendo em paz",
                        imagePath: "assets/images/pic2.png",
                      ),
                    ],
                  ),
                  SizedBox(height: deviceHeight * (16 / 922)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      PhotoCard(
                        message: "para sempre a gente",
                        imagePath: "assets/images/pic3.png",
                      ),
                      PhotoCard(
                        message: "eu te amo",
                        imagePath: "assets/images/pic4.png",
                      ),
                    ],
                  ),
                  SizedBox(height: deviceHeight * (16 / 922)),

                  // Send Love button — sends via Bluetooth
                  BlocBuilder<LoveBloc, LoveState>(
                    builder: (context, state) {
                      final isSending = state is LoveSending;
                      final isSent = state is LoveSent;

                      return ElevatedButton(
                        onPressed: isSending
                            ? null
                            : () {
                                context.read<LoveBloc>().add(SendLoveEvent());
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isSent
                              ? const Color(0xFFE91E63)
                              : const Color(0xFF002627),
                          minimumSize: Size(
                            deviceWidth * (350 / 428),
                            deviceHeight * (56 / 922),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: isSending
                              ? SizedBox(
                                  key: const ValueKey('loading'),
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Row(
                                  key: ValueKey(isSent ? 'sent' : 'send'),
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isSent
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      isSent ? "Amor enviado! ❤️" : "Enviar amor",
                                      style: TextStyle(
                                        color: Color(0xFFFFFFFF),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: deviceHeight * (16 / 922)),
                  OutlinedButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => LoveDialog(),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(
                        deviceWidth * (350 / 428),
                        deviceHeight * (56 / 922),
                      ),
                      side: BorderSide(color: Color(0xFF002627), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Icon(Icons.mail, color: Color(0xFF002627)),
                  ),
                ],
              ),

              // Heart rain overlay when love is received
              BlocBuilder<LoveBloc, LoveState>(
                builder: (context, state) {
                  if (state is LoveReceived) {
                    return HeartRainOverlay(
                      onComplete: () {
                        context.read<LoveBloc>().add(LoveDismissedEvent());
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
