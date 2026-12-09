import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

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
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Warna badge status sesuai token desain.
Color statusColor(BuildContext context, String status) =>
    AppTheme.statusColor(status, context);

/// Warna badge prioritas.
Color prioritasColor(String? prioritas) => AppTheme.priorityColor(prioritas);

/// Warna latar lembut badge status.
Color statusSoft(String status) => AppTheme.statusSoft(status);

/// Warna latar lembut badge prioritas.
Color prioritasSoft(String? prioritas) => AppTheme.prioritySoft(prioritas);
