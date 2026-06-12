import 'package:flutter/material.dart';

class LoveDialog extends StatelessWidget {
  const LoveDialog({super.key});

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.sizeOf(context).width;
    double deviceHeight = MediaQuery.sizeOf(context).height;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Transform.rotate(
        angle: 0.1,
        child: Container(
          width: deviceWidth * (350 / 390),
          height: deviceHeight * (500 / 922),
          decoration: const BoxDecoration(color: Color(0xFFFFFFFF)),
          child: const Center(
            child: Text(
              "Minha querida, \n\nprometo te amar para sempre.",
              style: TextStyle(
                fontFamily: 'BrittanySignature',
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: Color(0xFF002627),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
