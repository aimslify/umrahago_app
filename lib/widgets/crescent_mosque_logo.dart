import 'package:flutter/material.dart';

class CrescentMosqueLogo extends StatelessWidget {
  final double size;

  const CrescentMosqueLogo({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo1.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.nightlight_round,
                color: const Color(0xFFEAA72A),
                size: size * 0.9,
              ),
              Positioned(
                bottom: size * 0.05,
                child: Icon(
                  Icons.mosque,
                  color: const Color(0xFF0B3B2C),
                  size: size * 0.52,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
