import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../widgets/widgets.dart';

/// Layar detail permintaan: data, riwayat status, progres, lampiran.
class PermintaanDetailScreen extends StatefulWidget {
  const PermintaanDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<PermintaanDetailScreen> createState() => _PermintaanDetailScreenState();
}

class _PermintaanDetailScreenState extends State<PermintaanDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Provider dibuat per-halaman via ChangeNotifierProvider di build.
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PermintaanDetailProvider(
        context.read<ApiService>(),
        context.read<AuthProvider>(),
      )..load(widget.id),
      child: const _DetailBody(),
    );
  }
}

class _DetailBody extends StatefulWidget {
  const _DetailBody();

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PermintaanDetailProvider>();
    final detail = prov.detail;

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.permintaan.nomor ?? 'Detail Permintaan'),
      ),
      body: prov.loading
          ? const Center(child: CircularProgressIndicator())
          : prov.error != null
              ? ErrorView(
                  message: prov.error!,
                  onRetry: () => prov.load(
                    context.read<PermintaanDetailScreen>().id,
                  ),
                )
              : detail == null
                  ? const EmptyView(message: 'Data tidak tersedia.')
                  : _DetailContent(detail: detail),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail});

  final PermintaanDetail detail;

  @override
  Widget build(BuildContext context) {
    final p = detail.permintaan;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.judul, style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    StatusBadge(
                        label: p.statusLabel, color: statusColor(context, p.status)),
                    if (p.prioritas != null)
                      StatusBadge(
                          label: p.prioritas!,
                          color: prioritasColor(p.prioritas)),
                    if (p.overdue)
                      const StatusBadge(label: 'Overdue', color: Colors.red),
                  ],
                ),
              ],
            ),
          ),
        ),
        SectionCard(
          title: 'Informasi Permintaan',
          child: Column(
            children: [
              InfoRow('Nomor', p.nomor),
              InfoRow('Jenis', p.jenisLabel),
              InfoRow('Status', p.statusLabel),
              InfoRow('Prioritas', p.prioritas ?? '-'),
              InfoRow('Perangkat Daerah', p.opd),
              InfoRow('Pemohon', detail.pemohon ?? '-'),
              InfoRow('Developer', detail.developer ?? 'Belum ditugaskan'),
              InfoRow(
                'Target Tanggal',
                formatTanggal(p.targetTanggal),
                valueColor: p.overdue ? Colors.red : null,
              ),
              InfoRow('Terakhir Diperbarui', formatTanggalWib(p.updatedAt)),
            ],
          ),
        ),
        SectionCard(title: 'Deskripsi', child: Text(detail.deskripsi ?? '-')),
        _RiwayatSection(riwayat: detail.riwayat),
        if (detail.progres.isNotEmpty) _ProgresSection(progres: detail.progres),
        _LampiranSection(lampiran: detail.lampiran),
      ],
    );
  }
}

class _RiwayatSection extends StatelessWidget {
  const _RiwayatSection({required this.riwayat});

  final List<RiwayatStatus> riwayat;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Riwayat Status',
      child: riwayat.isEmpty
          ? const Text('Belum ada riwayat status.')
          : Column(
              children: [
                for (var i = 0; i < riwayat.length; i++)
                  TimelineTile(
                    isFirst: i == 0,
                    isLast: i == riwayat.length - 1,
                    color: statusColor(context, riwayat[i].statusKe),
                    title: riwayat[i].statusKeLabel,
                    subtitle: riwayat[i].catatan ?? '',
                    time: riwayat[i].user == '-'
                        ? formatTanggalWib(riwayat[i].waktu)
                        : '${riwayat[i].user} - ${formatTanggalWib(riwayat[i].waktu)}',
                  ),
              ],
            ),
    );
  }
}

class _ProgresSection extends StatelessWidget {
  const _ProgresSection({required this.progres});

  final List<Progres> progres;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Progres Pekerjaan',
      child: Column(
        children: [
          for (final g in progres)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (g.persentase != null)
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: (g.persentase ?? 0) / 100,
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text('${g.persentase}%'),
                      ],
                    ),
                  if (g.persentase != null) const SizedBox(height: 6),
                  Text(g.catatan),
                  Text(
                    '${g.user} - ${formatTanggalWib(g.createdAt)}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LampiranSection extends StatelessWidget {
  const _LampiranSection({required this.lampiran});

  final List<Lampiran> lampiran;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Lampiran',
      child: lampiran.isEmpty
          ? Text(
              'Tidak ada lampiran.',
              style: theme.textTheme.bodySmall,
            )
          : Column(
              children: [
                for (final l in lampiran)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(Icons.attach_file),
                    title: Text(l.namaFile, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${l.tipe} - ${l.ukuranLabel}'),
                  ),
              ],
            ),
    );
  }
}
