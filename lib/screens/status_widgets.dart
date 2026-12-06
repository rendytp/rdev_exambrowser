import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';

String two(int n) => n.toString().padLeft(2, '0');

/// Jam digital HH:mm:ss yang update tiap detik (hanya widget ini yang rebuild).
class ClockText extends StatefulWidget {
  final TextStyle? style;
  final String prefix;
  const ClockText({super.key, this.style, this.prefix = ''});
  @override
  State<ClockText> createState() => _ClockTextState();
}

class _ClockTextState extends State<ClockText> {
  DateTime _now = DateTime.now();
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
        '${widget.prefix}${two(_now.hour)}:${two(_now.minute)}:${two(_now.second)}',
        style: widget.style,
      );
}

/// Persentase baterai, diperbarui tiap 20 detik.
class BatteryText extends StatefulWidget {
  final TextStyle? style;
  final String prefix;
  const BatteryText({super.key, this.style, this.prefix = ''});
  @override
  State<BatteryText> createState() => _BatteryTextState();
}

class _BatteryTextState extends State<BatteryText> {
  int? _level;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _read();
    _t = Timer.periodic(const Duration(seconds: 20), (_) => _read());
  }

  Future<void> _read() async {
    try {
      final l = await Battery().batteryLevel;
      if (mounted) setState(() => _level = l);
    } catch (_) {}
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text('${widget.prefix}${_level ?? '--'}%', style: widget.style);
}

/// Logo aplikasi: assets/images/logo.png
class AppMark extends StatelessWidget {
  final double size;
  const AppMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.12),
        child: Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.image_not_supported, size: size * 0.8, color: Colors.grey),
        ),
      );
}