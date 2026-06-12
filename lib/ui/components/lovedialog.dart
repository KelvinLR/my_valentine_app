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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 20, top: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Preciso dizer que te amo, Victor",
                    style: TextStyle(
                      fontFamily: 'BrittanySignature',
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Color(0xFF002627),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "Obrigado por mudar completamente a minha vida pra melhor, é claro! amo seu abraço, seu beijo, seu carinho...\n\n Te amo muito muito muito, vamos conquistar muita coisa juntos e quero você ao meu lado em cada uma dessas conquistas. \n\n Com amor,",
                  style: TextStyle(
                    fontFamily: 'BrittanySignature',
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                    color: Color(0xFF002627),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(right: 20, bottom: 20),
                  child: Text(
                    "Seu namorado.",
                    style: TextStyle(
                      fontFamily: 'BrittanySignature',
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Color(0xFF002627),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
