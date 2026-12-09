import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Rail alur permintaan: lima langkah utama, dengan cabang Ditolak.
class WorkflowRail extends StatelessWidget {
  const WorkflowRail({super.key, required this.status});

  final String status;

  static const _steps = [
    ('diajukan', 'Diajukan', 'Permintaan diterima'),
    ('diverifikasi', 'Diverifikasi', 'Kebutuhan diperiksa admin'),
    ('disetujui', 'Disetujui', 'Developer ditugaskan'),
    ('dikerjakan', 'Dikerjakan', 'Pekerjaan berjalan'),
    ('selesai', 'Selesai', 'Hasil diserahkan'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ditolak = status == 'ditolak';
    final index = _steps.indexWhere((step) => step.$1 == status);
    final aktif = ditolak
        ? 1
        : index < 0
            ? (status == 'selesai' ? 4 : 0)
            : index;

    return Column(
      children: [
        for (var i = 0; i < _steps.length; i++)
          if (!(ditolak && i > 1))
            _Step(
              nomor: i + 1,
              label: ditolak && i == 1 ? 'Ditolak' : _steps[i].$2,
              hint: ditolak && i == 1
                  ? 'Permintaan tidak dilanjutkan'
                  : _steps[i].$3,
              state: ditolak && i == 1
                  ? _StepState.rejected
                  : i < aktif
                      ? _StepState.done
                      : i == aktif
                          ? _StepState.current
                          : _StepState.upcoming,
              isLast: ditolak ? i == 1 : i == _steps.length - 1,
              color: ditolak && i == 1
                  ? AppColors.danger
                  : AppTheme.statusColor(_steps[i].$1, context),
              theme: theme,
            ),
      ],
    );
  }
}

enum _StepState { done, current, upcoming, rejected }

class _Step extends StatelessWidget {
  const _Step({
    required this.nomor,
    required this.label,
    required this.hint,
    required this.state,
    required this.isLast,
    required this.color,
    required this.theme,
  });

  final int nomor;
  final String label;
  final String hint;
  final _StepState state;
  final bool isLast;
  final Color color;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final aktif = state == _StepState.current;
    final selesai = state == _StepState.done;
    final ditolak = state == _StepState.rejected;
    final markerColor = selesai || ditolak
        ? color
        : aktif
            ? theme.colorScheme.primary
            : theme.colorScheme.outlineVariant;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 21,
                  height: 21,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selesai || ditolak
                        ? markerColor
                        : aktif
                            ? theme.colorScheme.surface
                            : theme.colorScheme.surface,
                    border: Border.all(
                      color: markerColor,
                      width: aktif ? 2 : 1.4,
                    ),
                  ),
                  child: selesai
                      ? const Icon(Icons.check_rounded,
                          size: 12, color: Colors.white)
                      : ditolak
                          ? const Icon(Icons.close_rounded,
                              size: 12, color: Colors.white)
                          : Center(
                              child: Text(
                                '$nomor',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  color: aktif
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: selesai
                          ? markerColor.withValues(alpha: .5)
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 12,
                          color: aktif || selesai || ditolak
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (aktif) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Sekarang',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    hint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      color: ditolak
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
