import 'package:flutter/material.dart';

class PhotoDialog extends StatelessWidget {
  const PhotoDialog({
    super.key,
    required this.message,
    required this.imagePath,
  });

  final String message;
  final String imagePath;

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
          height: deviceHeight * (425 / 922),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            boxShadow: [
              BoxShadow(
                color: Color.fromARGB(38, 0, 0, 0),
                offset: Offset(1, 1),
                blurRadius: 4,
                spreadRadius: 1,
                blurStyle: BlurStyle.normal,
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  deviceWidth * (12 / 390),
                  deviceHeight * (12 / 922),
                  deviceWidth * (12 / 390),
                  deviceHeight * (16 / 922),
                ),
                child: SizedBox.square(
                  dimension: deviceHeight * (300 / 922),
                  child: Image.asset(imagePath, fit: BoxFit.cover),
                ),
              ),
              Text(
                message,
                style: TextStyle(
                  fontFamily: 'BrittanySignature',
                  fontWeight: FontWeight.w600,
                  fontSize: 24,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
