import 'package:flutter/material.dart';

class SlNeonLogo extends StatelessWidget {
  final double size;
  const SlNeonLogo({super.key, this.size = 90});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF121216),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(color: Colors.white12, width: 1.5),
        boxShadow: [
          BoxShadow(color: const Color(0xFF00F0FF).withOpacity(0.28), blurRadius: 18, offset: const Offset(-4, 0)),
          BoxShadow(color: const Color(0xFFFF1E96).withOpacity(0.28), blurRadius: 18, offset: const Offset(4, 0)),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(2.2, 1.5),
            child: Text(
              'SL',
              style: TextStyle(
                fontSize: size * 0.44,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: const Color(0xFFFF1E96),
                letterSpacing: -2,
              ),
            ),
          ),
          Transform.translate(
            offset: const Offset(-2.2, -1.5),
            child: Text(
              'SL',
              style: TextStyle(
                fontSize: size * 0.44,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF00F0FF),
                letterSpacing: -2,
              ),
            ),
          ),
          Text(
            'SL',
            style: TextStyle(
              fontSize: size * 0.44,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              color: Colors.white,
              letterSpacing: -2,
            ),
          ),
          Positioned(
            top: size * 0.14,
            right: size * 0.14,
            child: Container(
              width: size * 0.15,
              height: size * 0.15,
              decoration: BoxDecoration(
                color: const Color(0xFFFF2442),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: const Color(0xFFFF2442).withOpacity(0.8), blurRadius: 8)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
