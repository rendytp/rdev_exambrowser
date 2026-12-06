import 'package:flutter/material.dart';
import '../services/settings_store.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _lockDomain = true, _blockHeadset = true, _allowLeave = true;
  int _max = 3;
  final _pin = TextEditingController();

  @override
  void initState() {
    super.initState();
    () async {
      _lockDomain = await SettingsStore.getLockDomain();
      _blockHeadset = await SettingsStore.getBlockHeadset();
      _allowLeave = await SettingsStore.getAllowLeave();
      _max = await SettingsStore.getMaxViolations();
      if (mounted) setState(() {});
    }();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Pengawas')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SwitchListTile(
          title: const Text('Boleh keluar dari aplikasi'),
          subtitle: const Text('Tanpa hitungan pelanggaran dan keluar tanpa PIN. Mode Prioritas tetap ketat.'),
          value: _allowLeave,
          onChanged: (v) {
            setState(() => _allowLeave = v);
            SettingsStore.setAllowLeave(v);
          },
        ),
        SwitchListTile(
          title: const Text('Kunci ke domain ujian'),
          subtitle: const Text('Blokir pindah ke situs lain'),
          value: _lockDomain,
          onChanged: (v) {
            setState(() => _lockDomain = v);
            SettingsStore.setLockDomain(v);
          },
        ),
        SwitchListTile(
          title: const Text('Blokir headset / Bluetooth'),
          subtitle: const Text('Layar terkunci selama perangkat audio terhubung'),
          value: _blockHeadset,
          onChanged: (v) {
            setState(() => _blockHeadset = v);
            SettingsStore.setBlockHeadset(v);
          },
        ),
        ListTile(
          title: const Text('Batas pelanggaran sebelum ujian dikunci'),
          trailing: DropdownButton<int>(
            value: _max,
            items: [1, 2, 3, 5, 10].map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
            onChanged: (v) {
              if (v == null) return;
              setState(() => _max = v);
              SettingsStore.setMaxViolations(v);
            },
          ),
        ),
        const Divider(),
        TextField(
          controller: _pin,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'PIN pengawas baru (min. 4 digit)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: () async {
            if (_pin.text.length < 4) return;
            await SettingsStore.setPin(_pin.text);
            _pin.clear();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN diperbarui')));
            }
          },
          child: const Text('Simpan PIN'),
        ),
      ]),
    );
  }
}