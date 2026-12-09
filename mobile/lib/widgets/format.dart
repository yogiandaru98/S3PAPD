import 'package:flutter/material.dart';

/// Format tanggal Indonesia: `dd MMM yyyy HH:mm` + WIB.
String formatTanggalWib(String? iso) {
  if (iso == null || iso.isEmpty) return '-';
  final parsed = DateTime.tryParse(iso);
  if (parsed == null) return '-';
  // API mengirim ISO-8601 dengan offset +07:00. Normalisasi ke UTC lalu
  // tambahkan 7 jam agar hasil tidak bergantung zona waktu mesin/emulator.
  final dt = parsed.toUtc().add(const Duration(hours: 7));
  return '${dt.day.toString().padLeft(2, '0')} '
      '${_bulan[dt.month - 1]} ${dt.year} '
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} WIB';
}

/// Format tanggal `dd MMM yyyy` untuk target.
String formatTanggal(String? iso) {
  if (iso == null || iso.isEmpty) return '-';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return '-';
  return '${dt.day.toString().padLeft(2, '0')} ${_bulan[dt.month - 1]} ${dt.year}';
}

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Warna badge status sesuai desain sistem.
Color statusColor(BuildContext context, String status) {
  switch (status) {
    case 'diajukan':
      return Colors.blueGrey;
    case 'diverifikasi':
      return Colors.blue;
    case 'ditolak':
      return Colors.red;
    case 'disetujui':
      return Colors.indigo;
    case 'dikerjakan':
      return Colors.orange;
    case 'selesai':
      return Colors.green;
    default:
      return Theme.of(context).colorScheme.outline;
  }
}

/// Warna badge prioritas.
Color prioritasColor(String? prioritas) {
  switch (prioritas) {
    case 'tinggi':
      return Colors.red;
    case 'sedang':
      return Colors.amber.shade800;
    case 'rendah':
      return Colors.teal;
    default:
      return Colors.grey;
  }
}
