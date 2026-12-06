import 'package:flutter/material.dart';
import '../services/settings_store.dart';

/// Meminta PIN pengawas. Mengembalikan true bila PIN benar.
Future<bool> askAdminPin(BuildContext context) async {
  final pin = await SettingsStore.getPin();
  if (!context.mounted) return false;
  final c = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: const Text('PIN Pengawas'),
        content: TextField(
          controller: c,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Masukkan PIN', errorText: error),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              if (c.text == pin) {
                Navigator.pop(ctx, true);
              } else {
                setState(() => error = 'PIN salah');
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    ),
  );
  return ok ?? false;
}
