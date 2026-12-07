/// Fungsi format tampilan. Ditulis sendiri agar tidak perlu package intl.

/// 7000 -> "Rp7.000"
String rupiah(int nilai) {
  final teks = nilai.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < teks.length; i++) {
    // titik ribuan setiap 3 digit dari kanan
    if (i > 0 && (teks.length - i) % 3 == 0) buffer.write('.');
    buffer.write(teks[i]);
  }
  return '${nilai < 0 ? '-' : ''}Rp$buffer';
}

/// 5.0 -> "5", 4.85 -> "4,85", 3.5 -> "3,5"
String angka(double nilai) {
  if (nilai == nilai.roundToDouble()) return nilai.toInt().toString();
  var teks = nilai.toStringAsFixed(2);
  if (teks.endsWith('0')) teks = teks.substring(0, teks.length - 1);
  return teks.replaceAll('.', ',');
}

/// "4,85" atau "4.85" -> 4.85; teks tidak valid -> null
double? parseAngka(String teks) =>
    double.tryParse(teks.trim().replaceAll(',', '.'));

const _hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// DateTime -> "Sen, 7 Des 2026 09.05"
String tanggal(DateTime waktu) {
  final jam = waktu.hour.toString().padLeft(2, '0');
  final menit = waktu.minute.toString().padLeft(2, '0');
  return '${_hari[waktu.weekday - 1]}, ${waktu.day} ${_bulan[waktu.month - 1]} '
      '${waktu.year} $jam.$menit';
}
