import 'dart:math' as math;
import 'package:flutter/material.dart';

class PhotoCard extends StatefulWidget {
  const PhotoCard({super.key, required this.message});
  final String message;

  @override
  State<PhotoCard> createState() => _PhotoCardState();
}

class _PhotoCardState extends State<PhotoCard> {
  bool _girado = false;
  double _angulo = 0;

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.sizeOf(context).width;
    double deviceHeight = MediaQuery.sizeOf(context).height;
    var rng = math.Random();

    return GestureDetector(
      onLongPress: () {
        setState(() {
          _girado = !_girado;
          _angulo = rng.nextDouble() == 0 ? 4 : (rng.nextDouble() * 10) - 5;
        });
      },
      onTap: () {},
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: deviceWidth * (167 / 390),
        height: deviceHeight * (203 / 922),
        transform: Matrix4.rotationZ(_girado ? _angulo * math.pi / 180 : 0),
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
                deviceHeight * (10 / 922),
              ),
              child: SizedBox.square(
                dimension: deviceHeight * (141 / 922),
                child: const Placeholder(),
              ),
            ),
            Text(
              widget.message,
              style: TextStyle(
                fontFamily: 'BrittanySignature',
                fontWeight: FontWeight.w600,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
