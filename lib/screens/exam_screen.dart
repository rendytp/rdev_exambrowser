import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../services/kiosk_service.dart';
import '../services/settings_store.dart';
import '../services/url_utils.dart';
import '../widgets/status_widgets.dart';
import 'pin_dialog.dart';

enum ExamMode { url, qr, priority }

class ExamScreen extends StatefulWidget {
  final ExamMode mode;
  final Uri? url;
  const ExamScreen({super.key, required this.mode, this.url});
  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> with WidgetsBindingObserver {
  late final WebViewController _web;
  final _urlCtl = TextEditingController();
  Timer? _headsetTimer;

  int _violations = 0;
  int _maxViolations = 3;
  bool _lockDomain = true;
  bool _blockHeadset = true;
  bool _headsetOn = false;
  bool _locked = false;
  bool _loading = false;
  bool _ready = false;
  bool _urlError = false;
  String? _allowedHost;

  bool get _showUrlBar => widget.mode != ExamMode.qr;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _boot();
  }

  Future<void> _boot() async {
    final strict = widget.mode == ExamMode.priority;
    _lockDomain = strict ? true : await SettingsStore.getLockDomain();
    _blockHeadset = strict ? true : await SettingsStore.getBlockHeadset();
    _maxViolations = strict ? 1 : await SettingsStore.getMaxViolations();

    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    await WakelockPlus.enable();
    await KioskService.secure(true);
    await KioskService.lock();

    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) {
          if (mounted) setState(() => _loading = true);
        },
        onPageFinished: (_) async {
          // Domain "dikunci" setelah halaman pertama selesai dimuat, supaya
          // redirect awal (mis. forms.gle -> docs.google.com) tetap diizinkan.
          if (_allowedHost == null) {
            final cur = await _web.currentUrl();
            _allowedHost = Uri.tryParse(cur ?? '')?.host;
          }
          if (mounted) setState(() => _loading = false);
        },
        onNavigationRequest: (req) {
          final allowed = _allowedHost;
          if (!_lockDomain || allowed == null || allowed.isEmpty) return NavigationDecision.navigate;
          final host = Uri.tryParse(req.url)?.host ?? '';
          if (host.isEmpty || host == allowed || host.endsWith('.$allowed')) {
            return NavigationDecision.navigate;
          }
          _toast('Navigasi ke situs lain diblokir');
          return NavigationDecision.prevent;
        },
      ));

    if (widget.url != null) {
      _urlCtl.text = widget.url.toString();
      _web.loadRequest(widget.url!);
    }

    _headsetTimer = Timer.periodic(const Duration(seconds: 2), (_) => _checkHeadset());
    if (mounted) setState(() => _ready = true);
  }

  void _submit() {
    final u = parseExamUrl(_urlCtl.text);
    if (u == null) {
      setState(() => _urlError = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _urlError = false);
    _allowedHost = null;
    SettingsStore.setUrl(u.toString());
    _web.loadRequest(u);
  }

  void _reload() {
    if (_ready) _web.reload();
  }

  Future<void> _checkHeadset() async {
    if (!_blockHeadset) return;
    final on = await KioskService.headsetConnected();
    if (on != _headsetOn && mounted) setState(() => _headsetOn = on);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _violations++;
      HapticFeedback.vibrate();
    } else if (state == AppLifecycleState.resumed && _violations > 0) {
      if (_violations >= _maxViolations) setState(() => _locked = true);
      _toast('Peringatan: Anda keluar dari ujian ($_violations/$_maxViolations)', error: true);
    }
  }

  void _toast(String m, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m), backgroundColor: error ? Colors.red : null),
    );
  }

  Future<void> _exit() async {
    if (!await askAdminPin(context)) return;
    _headsetTimer?.cancel();
    await KioskService.unlock();
    await KioskService.secure(false);
    await WakelockPlus.disable();
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _unlockByAdmin() async {
    if (!await askAdminPin(context)) return;
    setState(() {
      _locked = false;
      _violations = 0;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _headsetTimer?.cancel();
    _urlCtl.dispose();
    super.dispose();
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : _exit(),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Stack(children: [
            Column(children: [
              _showUrlBar ? _urlBar() : _qrBar(),
              Expanded(child: _ready ? WebViewWidget(controller: _web) : const SizedBox()),
              if (_showUrlBar) _statusBar(),
            ]),
            if (_loading) const Positioned(top: 0, left: 0, right: 0, child: LinearProgressIndicator(minHeight: 2)),
            if (_headsetOn && _blockHeadset)
              _overlay(Icons.headset_off, 'Lepas headset / Bluetooth', 'Ujian dijeda sampai perangkat audio dilepas.'),
            if (_locked)
              _overlay(Icons.lock, 'Ujian dikunci', 'Terlalu banyak pelanggaran. Hubungi pengawas.',
                  action: FilledButton(onPressed: _unlockByAdmin, child: const Text('Buka kunci (pengawas)'))),
          ]),
        ),
      ),
    );
  }

  /// Halaman "Masuk URL": kolom link + tombol cari, refresh, tutup.
  Widget _urlBar() => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: Row(children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.only(left: 18, right: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFA9BFC9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _urlCtl,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.go,
                    onSubmitted: (_) => _submit(),
                    onChanged: (_) {
                      if (_urlError) setState(() => _urlError = false);
                    },
                    style: const TextStyle(fontSize: 15),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'Masukkan link/IP ujian',
                    ),
                  ),
                ),
                if (_urlError) const Icon(Icons.error, color: Colors.red, size: 22),
              ]),
            ),
          ),
          _circleBtn(Icons.search, const Color(0xFF1B2733), _submit),
          _circleBtn(Icons.refresh, const Color(0xFF1B2733), _reload),
          _circleBtn(Icons.close, const Color(0xFFE8572A), _exit),
        ]),
      );

  /// Halaman mode QR: baterai kiri, pill (refresh + tutup) tengah, jam kanan.
  Widget _qrBar() => Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Row(children: [
          const SizedBox(
            width: 64,
            child: BatteryText(style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Center(
              child: Container(
                width: 190,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF14232B),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  IconButton(icon: const Icon(Icons.refresh, color: Colors.white, size: 20), onPressed: _reload),
                  IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 20), onPressed: _exit),
                ]),
              ),
            ),
          ),
          const SizedBox(
            width: 82,
            child: Align(
              alignment: Alignment.centerRight,
              child: ClockText(style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            ),
          ),
        ]),
      );

  Widget _statusBar() {
    const st = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF455A64));
    return Container(
      height: 40,
      color: Colors.white,
      child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        BatteryText(prefix: 'BATERAI: ', style: st),
        SizedBox(width: 14),
        AppMark(size: 24),
        SizedBox(width: 14),
        ClockText(prefix: 'JAM:  ', style: st),
      ]),
    );
  }

  Widget _circleBtn(IconData icon, Color color, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Material(
          color: color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 48, height: 48, child: Icon(icon, color: Colors.white, size: 20)),
          ),
        ),
      );

  Widget _overlay(IconData icon, String title, String body, {Widget? action}) => Positioned.fill(
        child: Container(
          color: Colors.black87,
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 72),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(body, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
            if (action != null) ...[const SizedBox(height: 24), action],
          ]),
        ),
      );
}
