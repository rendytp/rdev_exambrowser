import 'package:flutter/material.dart';
import '../brand.dart';
import 'home_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F5),
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _BlobsPainter())),
        Positioned(top: size.height * 0.20, right: 24, child: Image.asset(
              'assets/images/logo.png',
              width: 70,
              height: 70,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.image_not_supported, size: 40, color: Colors.grey),
            )),
        Positioned(
          left: 28,
          top: size.height * 0.38,
          child: const Text('MASUK',
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: Color(0xFF6C7BD9))),
        ),
        Positioned(
          right: 28,
          top: size.height * 0.52,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5C6BE0),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            ),
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const HomeScreen())),
            child: const Text('LANJUTKAN', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
        Positioned(
          bottom: 10,
          left: 0,
          right: 0,
          child: Text(kAppName.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF607D8B))),
        ),
      ]),
    );
  }
}

class _BlobsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;

    // Gelombang gradasi di kiri-atas
    final top = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.88, 0)
      ..cubicTo(w * 0.99, h * 0.02, w * 0.95, h * 0.10, w * 0.70, h * 0.12)
      ..cubicTo(w * 0.55, h * 0.135, w * 0.50, h * 0.20, w * 0.35, h * 0.21)
      ..cubicTo(w * 0.20, h * 0.22, w * 0.08, h * 0.17, 0, h * 0.17)
      ..close();
    canvas.drawPath(
      top,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF9A825), Color(0xFFE9459A), Color(0xFFB03FC2)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.22)),
    );

    // Gelombang ungu di kiri-bawah
    final bottom = Path()
      ..moveTo(0, h)
      ..lineTo(0, h * 0.84)
      ..cubicTo(w * 0.15, h * 0.80, w * 0.28, h * 0.86, w * 0.30, h * 0.93)
      ..cubicTo(w * 0.31, h * 0.97, w * 0.30, h * 0.99, w * 0.28, h)
      ..close();
    canvas.drawPath(
      bottom,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB44BD8), Color(0xFF7B3FD0)],
        ).createShader(Rect.fromLTWH(0, h * 0.8, w * 0.3, h * 0.2)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}