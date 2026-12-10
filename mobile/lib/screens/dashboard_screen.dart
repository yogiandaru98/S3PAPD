import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_ringkasan.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/format.dart';
import '../widgets/widgets.dart';
import 'screen_detail.dart';

/// Ringkasan per peran: antrean, tenggat, dan beban kerja.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenPermintaan,
  });

  final ValueChanged<String> onOpenPermintaan;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RingkasanProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<RingkasanProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final ringkasan = prov.ringkasan;
    final user = auth.user;
    final nama = (user?.nama ?? 'Pengguna').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navy950,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: const BrandLockup(onDark: true, compact: true, markSize: 30),
        actions: [
          IconButton(
            onPressed: prov.loading
                ? null
                : () => context.read<RingkasanProvider>().load(),
            tooltip: 'Muat ulang ringkasan',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<RingkasanProvider>().load(),
        color: theme.colorScheme.primary,
        child: prov.loading && ringkasan == null
            ? const _DashboardSkeleton()
            : prov.error != null && ringkasan == null
                ? ErrorView(
                    message: prov.error!,
                    onRetry: () => context.read<RingkasanProvider>().load(),
                  )
                : ringkasan == null
                    ? const EmptyView(message: 'Ringkasan tidak tersedia.')
                    : ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 28),
                        children: [
                          _Greeting(
                            nama: nama,
                            peran: user?.peranLabel ?? '',
                            ringkasan: ringkasan,
                            onLihatSemua: () => widget.onOpenPermintaan(''),
                          ),
                          _StatusOverview(
                            ringkasan: ringkasan,
                            onSelected: widget.onOpenPermintaan,
                          ),
                          _Metrics(ringkasan: ringkasan),
                          _TerbaruSection(
                            items: ringkasan.terbaru,
                            onOpenSemua: () => widget.onOpenPermintaan(''),
                          ),
                          if (user?.isAdmin == true) ...[
                            _PerOpdSection(items: ringkasan.perOpd),
                            _PrioritasSection(
                              data: ringkasan.perPrioritas,
                              onSelected: widget.onOpenPermintaan,
                            ),
                            _BebanDeveloperSection(
                              items: ringkasan.bebanDeveloper,
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.nama,
    required this.peran,
    required this.ringkasan,
    required this.onLihatSemua,
  });

  final String nama;
  final String peran;
  final Ringkasan ringkasan;
  final VoidCallback onLihatSemua;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy900, AppColors.navy700],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy950.withValues(alpha: .18),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -36,
            top: -55,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cyan400.withValues(alpha: .15),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selamat bekerja, $nama',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .68),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${ringkasan.total} permintaan',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.1,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                peran,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .66),
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (ringkasan.terlambat > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: .24),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFFFCA5A5).withValues(alpha: .38),
                        ),
                      ),
                      child: Text(
                        '${ringkasan.terlambat} melewati target',
                        style: const TextStyle(
                          color: Color(0xFFFFE4E6),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: onLihatSemua,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Lihat semua',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusOverview extends StatelessWidget {
  const _StatusOverview({
    required this.ringkasan,
    required this.onSelected,
  });

  final Ringkasan ringkasan;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Sebaran status',
      icon: Icons.donut_large_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = (constraints.maxWidth - 8) / 2;
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in ringkasan.status.entries)
                SizedBox(
                  width: lebar,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelected(entry.key),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: statusColor(context, entry.key),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  ringkasan.labelStatus[entry.key] ?? entry.key,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${entry.value}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 19,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.ringkasan});

  final Ringkasan ringkasan;

  @override
  Widget build(BuildContext context) {
    final menunggu =
        ringkasan.jumlah('diajukan') + ringkasan.jumlah('diverifikasi');
    final items = [
      (
        'Melewati target',
        '${ringkasan.terlambat}',
        Icons.warning_amber_rounded,
        ringkasan.terlambat > 0
      ),
      ('Menunggu admin', '$menunggu', Icons.schedule_rounded, false),
      (
        'Dikerjakan',
        '${ringkasan.jumlah('dikerjakan')}',
        Icons.trending_up_rounded,
        false
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _MetricCard(
                label: items[i].$1,
                value: items[i].$2,
                icon: items[i].$3,
                danger: items[i].$4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.danger,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = danger ? theme.colorScheme.error : theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 21,
              color: color,
            ),
          ),
          Text(
            label,
            maxLines: 2,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 9.5,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _TerbaruSection extends StatelessWidget {
  const _TerbaruSection({required this.items, required this.onOpenSemua});

  final List<Permintaan> items;
  final VoidCallback onOpenSemua;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Permintaan terbaru',
      icon: Icons.update_rounded,
      trailing: TextButton(
        onPressed: onOpenSemua,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 32),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: const Text('Semua', style: TextStyle(fontSize: 11)),
      ),
      child: items.isEmpty
          ? const Text('Belum ada permintaan.')
          : Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(height: 18),
                  _TerbaruRow(item: items[i]),
                ],
              ],
            ),
    );
  }
}

class _TerbaruRow extends StatelessWidget {
  const _TerbaruRow({required this.item});

  final Permintaan item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PermintaanDetailScreen(id: item.id)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 32,
              decoration: BoxDecoration(
                color: statusColor(context, item.status),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.judul,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontSize: 12),
                  ),
                  Text(
                    '${item.nomor} · ${item.opd}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusBadge(
              label: item.statusLabel,
              color: statusColor(context, item.status),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerOpdSection extends StatelessWidget {
  const _PerOpdSection({required this.items});

  final List<OpdRingkasan> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maks = items.fold<int>(1, (a, b) => b.jumlah > a ? b.jumlah : a);
    final tampil = [...items]..sort((a, b) => b.jumlah.compareTo(a.jumlah));
    return SectionCard(
      title: 'Permintaan per OPD',
      icon: Icons.apartment_rounded,
      child: items.isEmpty
          ? const Text('Belum ada data perangkat daerah.')
          : Column(
              children: [
                for (final opd in tampil.take(5))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                opd.nama,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '${opd.jumlah}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontSize: 10,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: opd.jumlah / maks,
                            minHeight: 5,
                            backgroundColor:
                                theme.colorScheme.surfaceContainerHighest,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PrioritasSection extends StatelessWidget {
  const _PrioritasSection({
    required this.data,
    required this.onSelected,
  });

  final Map<String, int> data;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Sebaran prioritas',
      icon: Icons.flag_outlined,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in data.entries)
            ActionChip(
              onPressed: entry.value > 0 ? () => onSelected('') : null,
              avatar: Icon(
                Icons.flag_rounded,
                size: 14,
                color: prioritasColor(entry.key),
              ),
              label: Text(
                '${entry.key} · ${entry.value}',
                style: const TextStyle(fontSize: 10.5),
              ),
            ),
        ],
      ),
    );
  }
}

class _BebanDeveloperSection extends StatelessWidget {
  const _BebanDeveloperSection({required this.items});

  final List<DeveloperPilihan> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Beban developer',
      icon: Icons.groups_2_outlined,
      child: items.isEmpty
          ? const Text('Belum ada developer.')
          : Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const Divider(height: 16),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Text(
                          items[i].nama.trim().isEmpty
                              ? '?'
                              : items[i]
                                  .nama
                                  .trim()
                                  .substring(0, 1)
                                  .toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          items[i].nama,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${items[i].tugasAktif} tugas aktif',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: items[i].tugasAktif > 0
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.colorScheme.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(8),
          ),
        );
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        Container(
            height: 150,
            decoration: BoxDecoration(
              color: base,
              borderRadius: BorderRadius.circular(26),
            )),
        const SizedBox(height: 14),
        bar(double.infinity, 120),
        const SizedBox(height: 14),
        bar(double.infinity, 86),
        const SizedBox(height: 14),
        bar(double.infinity, 180),
      ],
    );
  }
}
