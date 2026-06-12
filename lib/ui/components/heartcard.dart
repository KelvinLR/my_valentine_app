import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_valentine_app/bloc/connection/connection_bloc.dart';

class HeartCard extends StatefulWidget {
  const HeartCard({super.key});

  @override
  State<HeartCard> createState() => _HeartCardState();
}

class _HeartCardState extends State<HeartCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.sizeOf(context).width;
    double deviceHeight = MediaQuery.sizeOf(context).height;

    return BlocConsumer<ConnectionBloc, ConnectionState>(
      listener: (context, state) {
        if (state is ConnectionConnected) {
          _pulseController.stop();
          Future.delayed(const Duration(milliseconds: 800), () {
            if (context.mounted) {
              Navigator.pushReplacementNamed(context, '/home');
            }
          });
        }
      },
      builder: (context, state) {
        final isSearching = state is ConnectionSearching;
        final isConnecting = state is ConnectionConnecting;
        final isConnected = state is ConnectionConnected;
        final permDenied = state is ConnectionPermissionDenied;

        String statusText = 'Toque no coração para conectar';
        String subtitleText = 'Ligue o Bluetooth e fique perto';
        IconData statusIcon = Icons.bluetooth;
        Color statusColor = const Color(0xFF002627);

        if (isSearching) {
          statusText = 'Procurando seu amor...';
          subtitleText = 'Peça para abrirem o app também';
          statusIcon = Icons.bluetooth_searching;
          statusColor = const Color(0xFF1565C0);
        } else if (isConnecting) {
          statusText = 'Conectando...';
          subtitleText = 'Quase lá!';
          statusIcon = Icons.bluetooth_connected;
          statusColor = const Color(0xFFFF8F00);
        } else if (isConnected) {
          statusText = 'Conectados! ❤️';
          subtitleText = 'Indo para a surpresa...';
          statusIcon = Icons.favorite;
          statusColor = const Color(0xFFE91E63);
        } else if (state is ConnectionError) {
          statusText = 'Ops! Algo deu errado';
          subtitleText = state.message;
          statusIcon = Icons.error_outline;
          statusColor = const Color(0xFFD32F2F);
        } else if (permDenied) {
          statusText = 'Permissão necessária';
          subtitleText = 'Precisamos do Bluetooth para conectar vocês';
          statusIcon = Icons.lock_outline;
          statusColor = const Color(0xFFD32F2F);
        }

        return Container(
          width: deviceWidth * (350 / 390),
          height: deviceHeight * (480 / 922),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(38, 0, 0, 0),
                offset: const Offset(1, 1),
                blurRadius: 4,
                spreadRadius: 1,
                blurStyle: BlurStyle.normal,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status icon
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Icon(
                  statusIcon,
                  key: ValueKey(statusIcon),
                  size: 36,
                  color: statusColor,
                ),
              ),

              SizedBox(height: deviceHeight * (16 / 922)),

              // Title
              Text(
                'Vamos nos conectar',
                style: TextStyle(
                  fontFamily: 'Quicksand',
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: const Color(0xFF002627),
                ),
              ),

              SizedBox(height: deviceHeight * (12 / 922)),

              // Subtitle / status
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  subtitleText,
                  key: ValueKey(subtitleText),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                    color: statusColor.withAlpha(180),
                  ),
                ),
              ),

              SizedBox(height: deviceHeight * (30 / 922)),

              // Pulsing heart button
              GestureDetector(
                onTap: () {
                  if (!isSearching && !isConnecting && !isConnected) {
                    final bloc = context.read<ConnectionBloc>();
                    bloc.add(CheckPermissionsEvent());
                  }
                },
                child: ListenableBuilder(
                  listenable: _pulseAnimation,
                  builder: (context, child) {
                    final scale = (isSearching || isConnecting)
                        ? _pulseAnimation.value
                        : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: isConnected
                            ? [
                                const Color(0xFFE91E63),
                                const Color(0xFFC2185B),
                              ]
                            : [
                                const Color(0xFFFF8A80),
                                const Color(0xFFE91E63),
                              ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFE91E63).withAlpha(80),
                          blurRadius: isSearching ? 24 : 12,
                          spreadRadius: isSearching ? 4 : 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(
                        isConnected ? Icons.favorite : Icons.favorite_border,
                        color: Colors.white,
                        size: 56,
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: deviceHeight * (24 / 922)),

              // Status text
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  statusText,
                  key: ValueKey(statusText),
                  style: TextStyle(
                    fontFamily: 'Quicksand',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: statusColor,
                  ),
                ),
              ),

              SizedBox(height: deviceHeight * (20 / 922)),

              // Loading indicator when searching
              if (isSearching || isConnecting)
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
