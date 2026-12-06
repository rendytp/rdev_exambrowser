/// Mengubah teks (hasil ketik / QR) menjadi Uri http(s). null bila tidak valid.
Uri? parseExamUrl(String raw) {
  var t = raw.trim();
  if (t.isEmpty) return null;
  if (!t.startsWith('http://') && !t.startsWith('https://')) t = 'https://$t';
  final u = Uri.tryParse(t);
  if (u == null || u.host.isEmpty) return null;
  return u;
}
