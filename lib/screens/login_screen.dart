import 'package:flutter/material.dart';

const _blue = Color(0xFF5B72E8);

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF0EF),
      body: Stack(
        children: [
          // blob atas (oranye -> pink -> ungu)
          Positioned.fill(child: CustomPaint(painter: _BlobPainter())),

          // logo kanan atas
          Positioned(
            top: 100,
            right: 28,
            child: Image.asset('assets/images/logo.png',
                width: 70,
                height: 70,
                errorBuilder: (_, __, ___) => Container(width: 70, height: 70, color: Colors.yellow)),
          ),

          // judul
          const Positioned(
            left: 28,
            top: 270,
            child: Text('MASUK',
                style: TextStyle(color: _blue, fontSize: 26, fontWeight: FontWeight.bold)),
          ),

          // tombol CEK
          Positioned(
            right: 28,
            top: 400,
            child: SizedBox(
              width: 112,
              height: 46,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
                ),
                child: const Text('CEK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ),

          // footer
          const Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Center(
              child: Text('RDEV EXAMBROWSER',
                  style: TextStyle(color: Color(0xFF3E7C86), fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;

    // ---- atas ----
    final top = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.02)
      ..cubicTo(w * 0.92, h * 0.07, w * 0.75, h * 0.13, w * 0.55, h * 0.10)
      ..cubicTo(w * 0.40, h * 0.075, w * 0.30, h * 0.03, w * 0.12, h * 0.045)
      ..lineTo(0, h * 0.06)
      ..close();
    canvas.drawPath(
      top,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFA726), Color(0xFFE040A0), Color(0xFFB03CC8)],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.14)),
    );

    // ---- bawah kiri ----
    final bottom = Path()
      ..moveTo(0, h * 0.72)
      ..cubicTo(w * 0.15, h * 0.70, w * 0.22, h * 0.76, w * 0.20, h * 0.82)
      ..cubicTo(w * 0.17, h * 0.90, w * 0.25, h * 0.95, w * 0.40, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      bottom,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFB03CC8), Color(0xFF6A3FD0)],
        ).createShader(Rect.fromLTWH(0, h * 0.7, w * 0.45, h * 0.3)),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
