import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../brand.dart';
import '../services/settings_store.dart';
import '../services/url_utils.dart';
import 'exam_screen.dart';
import 'pin_dialog.dart';
import 'qr_screen.dart';
import 'settings_screen.dart';

const kPrimary = Color(0xFF8387FF); // warna latar & tombol
const kIconBg = Color(0xFFCDD0FF); // kotak ikon menu
const kIconBgKeluar = Color(0xFFFFC5B2); // kotak ikon "Keluar"

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _clock;
  DateTime _now = DateTime.now();

  final _pageCtrl = PageController();
  Timer? _slider;
  int _page = 0;

  // Taruh 3 gambar banner di assets/images/
  final _banners = const [
    'assets/images/banner_keep_calm.png',
    'assets/images/banner_ujian_tanpa_kertas.png',
    'assets/images/banner_rdev.png',
  ];

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _slider = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_pageCtrl.hasClients) return;
      final next = (_page + 1) % _banners.length;
      _pageCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _slider?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _toast(String m) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(m)));
  }

  void _openExam(ExamMode mode, [Uri? url]) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ExamScreen(mode: mode, url: url)));
  }

  Future<void> _scan() async {
    final raw = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const QrScreen()));
    if (raw == null || !mounted) return;
    final uri = parseExamUrl(raw);
    if (uri == null) {
      _toast('QR bukan alamat web yang valid');
      return;
    }
    await SettingsStore.setUrl(uri.toString());
    if (!mounted) return;
    _openExam(ExamMode.qr, uri);
  }

  void _developer() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Developer'),
        content: Text('$kAppName\n$kTagline'),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (await askAdminPin(context) && mounted) {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              }
            },
            child: const Text('PENGATURAN'),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('TUTUP')),
        ],
      ),
    );
  }

  void _removeAds() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Iklan'),
        content: const Text('Fitur ini belum tersedia.'),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('TUTUP'))],
      ),
    );
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  ({IconData icon, String title, String sub}) get _greeting {
    final h = _now.hour;
    if (h >= 4 && h < 11) {
      return (icon: Icons.wb_twilight, title: 'Selamat pagi, Semangat belajar', sub: 'Good morning');
    } else if (h >= 11 && h < 15) {
      return (icon: Icons.wb_sunny_outlined, title: 'Selamat siang, Tetap semangat', sub: 'Good afternoon');
    } else if (h >= 15 && h < 18) {
      return (icon: Icons.wb_twilight, title: 'Selamat sore, Jangan menyerah', sub: 'Good evening');
    }
    return (icon: Icons.nightlight_outlined, title: 'Selamat malam, Selamat istirahat', sub: 'Have a nice dream');
  }

  @override
  Widget build(BuildContext context) {
    final g = _greeting;
    final time = '${_two(_now.hour)}:${_two(_now.minute)}:${_two(_now.second)}';

    return Scaffold(
      backgroundColor: kPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // ===== HEADER =====
            SizedBox(
              height: 160,
              child: Stack(
                children: [
                  Positioned(
                    right: 24,
                    top: 0,
                    child: Image.asset('assets/images/shooting_star.png',
                        width: 90,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.auto_awesome, color: Colors.amber, size: 70)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(time,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Icon(g.icon, color: Colors.white, size: 40),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 220,
                          child: Text(g.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  height: 1.2,
                                  fontWeight: FontWeight.bold)),
                        ),
                        Text(g.sub, style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ===== KARTU PUTIH =====
            Expanded(
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 7),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: LayoutBuilder(builder: (context, c) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: c.maxHeight),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const SizedBox(height: 12),
                            _banner(),
                            const SizedBox(height: 26),
                            _menuRow([
                              _MenuItem('SCAN QRCODE', 'assets/images/ic_scan.png', Icons.qr_code_scanner, kIconBg, _scan),
                              _MenuItem('MASUK URL', 'assets/images/ic_url.png', Icons.link, kIconBg, () => _openExam(ExamMode.url)),
                              _MenuItem('MODE PRIORITAS', 'assets/images/ic_priority.png', Icons.tablet_android, kIconBg, () => _openExam(ExamMode.priority)),
                            ]),
                            const SizedBox(height: 14),
                            _menuRow([
                              _MenuItem('DEVELOPER', 'assets/images/ic_developer.png', Icons.person, kIconBg, _developer),
                              _MenuItem('KELUAR', 'assets/images/ic_exit.png', Icons.exit_to_app, kIconBgKeluar, () => SystemNavigator.pop()),
                            ]),
                            const SizedBox(height: 14),
                            SizedBox(
                              width: 162,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _removeAds,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimary,
                                  foregroundColor: Colors.white,
                                  elevation: 3,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                ),
                                child: const Text('HAPUS IKLAN',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const Spacer(),
                            // Slot iklan 320x50 (ganti dengan AdWidget bila memakai google_mobile_ads)
                            const SizedBox(width: 320, height: 50),
                            const SizedBox(height: 46),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _banner() {
    return Container(
      width: 328,
      height: 185,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageCtrl,
              itemCount: _banners.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => Image.asset(_banners[i],
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: const Color(0xFFBFD9FF))),
            ),
            Positioned(
              bottom: 4,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _banners.length,
                  (i) => Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _page ? Colors.white : Colors.white54,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(List<_MenuItem> items) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items
          .map((e) => SizedBox(
                width: 86,
                child: Column(
                  children: [
                    Material(
                      color: e.bg,
                      borderRadius: BorderRadius.circular(18),
                      elevation: 3,
                      shadowColor: Colors.black26,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: e.onTap,
                        child: SizedBox(
                          width: 62,
                          height: 62,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Image.asset(e.asset,
                                errorBuilder: (_, __, ___) => Icon(e.fallback, size: 34, color: Colors.black54)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(e.label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10.5, color: Colors.black87)),
                  ],
                ),
              ))
          .toList(),
    );
  }
}

class _MenuItem {
  final String label, asset;
  final IconData fallback;
  final Color bg;
  final VoidCallback onTap;
  _MenuItem(this.label, this.asset, this.fallback, this.bg, this.onTap);
}