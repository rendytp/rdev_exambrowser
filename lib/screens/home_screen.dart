import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../brand.dart';
import '../services/url_utils.dart';
import '../widgets/status_widgets.dart';
import 'exam_screen.dart';
import 'pin_dialog.dart';
import 'qr_screen.dart';
import 'settings_screen.dart';

const _bg = Color(0xFF8388FF);

class _Greeting {
  final IconData icon;
  final String title;
  final String sub;
  const _Greeting(this.icon, this.title, this.sub);
}

_Greeting _greetingFor(int h) {
  if (h >= 4 && h < 11) return const _Greeting(Icons.wb_twilight, 'Selamat pagi, Semangat belajar', 'Have a great day');
  if (h >= 11 && h < 15) return const _Greeting(Icons.wb_sunny_outlined, 'Selamat siang, Tetap fokus', 'Keep going');
  if (h >= 15 && h < 18) return const _Greeting(Icons.wb_cloudy_outlined, 'Selamat sore, Semangat terus', 'Almost there');
  return const _Greeting(Icons.nightlight_outlined, 'Selamat malam, Selamat istirahat', 'Have a nice dream');
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<bool> _confirm(String title, String body, {String ok = 'Lanjut'}) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(ok)),
        ],
      ),
    );
    return r ?? false;
  }

  Future<void> _scanQr() async {
    final raw = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const QrScreen()));
    if (raw == null || !mounted) return;
    final u = parseExamUrl(raw);
    if (u == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('QR tidak berisi link yang valid')));
      return;
    }
    Navigator.push(context, MaterialPageRoute(builder: (_) => ExamScreen(mode: ExamMode.qr, url: u)));
  }

  void _openUrl() =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamScreen(mode: ExamMode.url)));

  Future<void> _openPriority() async {
    final ok = await _confirm(
      'Mode Prioritas',
      'Mode ketat: ujian dikunci ke satu domain, headset/Bluetooth diblokir, dan layar langsung terkunci pada pelanggaran pertama.',
      ok: 'Mulai',
    );
    if (ok && mounted) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ExamScreen(mode: ExamMode.priority)));
    }
  }

  void _about() => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text(kAppName),
          content: const Text('Versi 1.0.0\nBrowser ujian berbasis web (CBT) dengan mode terkunci.'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
        ),
      );

  Future<void> _quit() async {
    if (await _confirm('Keluar', 'Tutup aplikasi?', ok: 'Keluar')) SystemNavigator.pop();
  }

  Future<void> _settings() async {
    if (!await askAdminPin(context) || !mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final g = _greetingFor(DateTime.now().hour);
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const ClockText(style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              Icon(g.icon, color: Colors.white, size: 46),
              const SizedBox(height: 8),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(g.title,
                        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 1.15)),
                    const SizedBox(height: 2),
                    Text(g.sub, style: const TextStyle(color: Colors.white, fontSize: 16)),
                  ]),
                ),
                const Icon(Icons.auto_awesome, color: Color(0xFFFFC83D), size: 84),
              ]),
            ]),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(children: [
                  _banner(),
                  const SizedBox(height: 26),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 12,
                    runSpacing: 22,
                    children: [
                      _MenuTile(icon: Icons.qr_code_scanner, label: 'SCAN QRCODE', bg: const Color(0xFFD0D3FF), onTap: _scanQr),
                      _MenuTile(icon: Icons.language, label: 'MASUK URL', bg: const Color(0xFFD0D3FF), onTap: _openUrl),
                      _MenuTile(icon: Icons.menu_book, label: 'MODE PRIORITAS', bg: const Color(0xFFD0D3FF), onTap: _openPriority),
                      _MenuTile(icon: Icons.laptop_mac, label: 'DEVELOPER', bg: const Color(0xFFD0D3FF), onTap: _about),
                      _MenuTile(icon: Icons.science, label: 'KELUAR', bg: const Color(0xFFFFC2AD), onTap: _quit),
                    ],
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: 250,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _bg,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      ),
                      onPressed: _settings,
                      child: const Text('PENGATURAN', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _banner() => ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: 190,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF7EC8F5), Color(0xFFCDEBFF)],
            ),
          ),
          child: Stack(children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 55,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF9BD36A), Color(0xFFC9E26B)]),
                  borderRadius: BorderRadius.vertical(top: Radius.elliptical(220, 40)),
                ),
              ),
            ),
            Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const AppMark(size: 56),
                const SizedBox(height: 8),
                Text(kAppName.toUpperCase(),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1F3A93), letterSpacing: 1)),
                const Text(kTagline,
                    style: TextStyle(fontStyle: FontStyle.italic, color: Color(0xFF1F3A93), fontWeight: FontWeight.w600)),
              ]),
            ),
          ]),
        ),
      );
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final VoidCallback onTap;
  const _MenuTile({required this.icon, required this.label, required this.bg, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: SizedBox(
          width: 92,
          child: Column(children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(26)),
              child: Icon(icon, size: 40, color: const Color(0xFF3F4A9E)),
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ]),
        ),
      );
}
