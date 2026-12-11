/// 1500000 -> "Rp 1.500.000"
String rupiah(int nominal) {
  final s = nominal.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${nominal < 0 ? '-' : ''}Rp $buf';
}

/// DateTime(2026, 10, 25) -> "25/10/2026"
String tanggalPendek(DateTime d) => '${d.day}/${d.month}/${d.year}';
