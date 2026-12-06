import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Scan QR berisi URL ujian. Mengembalikan teks QR lewat Navigator.pop.
class QrScreen extends StatefulWidget {
  const QrScreen({super.key});
  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Ujian')),
      body: MobileScanner(
        onDetect: (capture) {
          if (_done) return;
          final v = capture.barcodes.isNotEmpty ? capture.barcodes.first.rawValue : null;
          if (v != null && v.isNotEmpty) {
            _done = true;
            Navigator.pop(context, v);
          }
        },
      ),
    );
  }
}
