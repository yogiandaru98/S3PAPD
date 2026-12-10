import 'dart:io';

import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_ringkasan.dart';
import '../providers/providers_server_permintaan.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/format.dart';
import '../widgets/widgets.dart';
import '../widgets/workflow_rail.dart';
import 'permintaan_form_screen.dart';

/// Layar detail permintaan: informasi, alur, riwayat, progres, dan aksi.
class PermintaanDetailScreen extends StatefulWidget {
  const PermintaanDetailScreen({super.key, required this.id});

  final int id;

  @override
  State<PermintaanDetailScreen> createState() => _PermintaanDetailScreenState();
}

class _PermintaanDetailScreenState extends State<PermintaanDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PermintaanDetailProvider(
        context.read<ApiService>(),
        context.read<AuthProvider>(),
      )..load(widget.id),
      child: _DetailBody(id: widget.id),
    );
  }
}

class _DetailBody extends StatefulWidget {
  const _DetailBody({required this.id});

  final int id;

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PermintaanDetailProvider>();
    final detail = prov.detail;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(detail?.permintaan.nomor ?? 'Detail permintaan'),
        actions: [
          IconButton(
            onPressed: () =>
                context.read<PermintaanDetailProvider>().load(widget.id),
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: prov.loading && detail == null
          ? const Center(child: CircularProgressIndicator())
          : prov.error != null && detail == null
              ? ErrorView(
                  message: prov.error!,
                  onRetry: () =>
                      context.read<PermintaanDetailProvider>().load(widget.id),
                )
              : detail == null
                  ? const EmptyView(message: 'Data tidak tersedia.')
                  : RefreshIndicator(
                      onRefresh: () => context
                          .read<PermintaanDetailProvider>()
                          .load(widget.id),
                      color: theme.colorScheme.primary,
                      child: _DetailContent(detail: detail),
                    ),
      bottomNavigationBar: detail != null && detail.aksi.adaAksi
          ? _ActionDock(detail: detail)
          : null,
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.detail});

  final PermintaanDetail detail;

  @override
  Widget build(BuildContext context) {
    final p = detail.permintaan;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: detail.aksi.adaAksi ? 108 : 28),
      children: [
        _DetailHero(detail: detail),
        SectionCard(
          title: 'Informasi permintaan',
          icon: Icons.info_outline_rounded,
          child: _InfoGrid(detail: detail),
        ),
        SectionCard(
          title: 'Deskripsi kebutuhan',
          icon: Icons.notes_rounded,
          child: Text(
            detail.deskripsi ?? 'Tidak ada deskripsi.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  height: 1.6,
                ),
          ),
        ),
        SectionCard(
          title: 'Alur permintaan',
          icon: Icons.route_outlined,
          child: WorkflowRail(status: p.status),
        ),
        if (detail.progres.isNotEmpty) _ProgresSection(progres: detail.progres),
        _RiwayatSection(riwayat: detail.riwayat),
        _LampiranSection(lampiran: detail.lampiran),
      ],
    );
  }
}

class _DetailHero extends StatelessWidget {
  const _DetailHero({required this.detail});

  final PermintaanDetail detail;

  @override
  Widget build(BuildContext context) {
    final p = detail.permintaan;
    final target = formatTanggal(p.targetTanggal);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy950, AppColors.navy900, AppColors.navy700],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy950.withValues(alpha: .2),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cyan400.withValues(alpha: .15),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    p.nomor,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .62),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (p.overdue)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: .24),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFFFCA5A5).withValues(alpha: .45),
                        ),
                      ),
                      child: const Text(
                        'Melewati target',
                        style: TextStyle(
                          color: Color(0xFFFFE4E6),
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                p.judul,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _HeroPill(
                    label: p.statusLabel,
                    color: statusColor(context, p.status),
                  ),
                  if (p.prioritas != null)
                    _HeroPill(
                      label: p.prioritas!,
                      color: prioritasColor(p.prioritas),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 14,
                    color: Colors.white.withValues(alpha: .62),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Target $target',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .72),
                      fontSize: 10.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.person_outline_rounded,
                    size: 14,
                    color: Colors.white.withValues(alpha: .62),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      detail.developer ?? 'Belum ditugaskan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .72),
                        fontSize: 10.5,
                      ),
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

class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.detail});

  final PermintaanDetail detail;

  @override
  Widget build(BuildContext context) {
    final p = detail.permintaan;
    final items = [
      ('Jenis', p.jenisLabel),
      ('Perangkat daerah', p.opd),
      ('Pemohon', detail.pemohon ?? '-'),
      ('Developer', detail.developer ?? 'Belum ditugaskan'),
      ('Target tanggal', formatTanggal(p.targetTanggal)),
      ('Diperbarui', formatTanggalWib(p.updatedAt)),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final satuKolom = constraints.maxWidth < 290;
        final lebar =
            satuKolom ? constraints.maxWidth : (constraints.maxWidth - 16) / 2;
        return Wrap(
          spacing: 16,
          runSpacing: 14,
          children: [
            for (final (label, value) in items)
              SizedBox(
                width: lebar,
                child: _InfoCell(label: label, value: value),
              ),
          ],
        );
      },
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 10,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ],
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
      title: 'Progres pekerjaan',
      icon: Icons.trending_up_rounded,
      trailing: Text(
        '${progres.length} catatan',
        style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
      ),
      child: Column(
        children: [
          for (var i = 0; i < progres.length; i++)
            Padding(
              padding:
                  EdgeInsets.only(bottom: i == progres.length - 1 ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          progres[i].user,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                      if (progres[i].persentase != null)
                        Text(
                          '${progres[i].persentase}%',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontSize: 10,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    progres[i].catatan,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      height: 1.45,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  if (progres[i].persentase != null) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (progres[i].persentase ?? 0) / 100,
                        minHeight: 5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    formatTanggalWib(progres[i].createdAt),
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RiwayatSection extends StatelessWidget {
  const _RiwayatSection({required this.riwayat});

  final List<RiwayatStatus> riwayat;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Riwayat status',
      icon: Icons.history_rounded,
      trailing: Text(
        '${riwayat.length} catatan',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
      ),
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
                    subtitle: [
                      if (riwayat[i].user != '-') riwayat[i].user,
                      if (riwayat[i].catatan != null) riwayat[i].catatan!,
                    ].join(' · '),
                    time: formatTanggalWib(riwayat[i].waktu),
                  ),
              ],
            ),
    );
  }
}

class _LampiranSection extends StatefulWidget {
  const _LampiranSection({required this.lampiran});

  final List<Lampiran> lampiran;

  @override
  State<_LampiranSection> createState() => _LampiranSectionState();
}

class _LampiranSectionState extends State<_LampiranSection> {
  int? _mengunduh;

  Future<void> _unduh(Lampiran file) async {
    if (_mengunduh != null) return;
    setState(() => _mengunduh = file.id);
    try {
      final bytes = await context.read<ApiService>().unduhLampiran(file.id);
      final dir = await getTemporaryDirectory();
      final aman = file.namaFile.replaceAll(RegExp(r'[^\w\.\-]'), '_');
      final tujuan = File('${dir.path}/$aman');
      await tujuan.writeAsBytes(bytes, flush: true);
      final hasil = await OpenFilex.open(tujuan.path);
      if (hasil.type != ResultType.done && mounted) {
        _pesan(hasil.message.isEmpty
            ? 'Berkas tersimpan di ${tujuan.path}'
            : hasil.message);
      }
    } on ApiException catch (e) {
      _pesan(e.message);
    } catch (_) {
      _pesan('Gagal mengunduh lampiran.');
    } finally {
      if (mounted) setState(() => _mengunduh = null);
    }
  }

  void _pesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lampiran = widget.lampiran;
    return SectionCard(
      title: 'Lampiran',
      icon: Icons.attach_file_rounded,
      trailing: Text(
        '${lampiran.length} file',
        style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
      ),
      child: lampiran.isEmpty
          ? Text(
              'Tidak ada lampiran dari pemohon.',
              style: theme.textTheme.bodySmall,
            )
          : Column(
              children: [
                for (final file in lampiran)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: _mengunduh == null ? () => _unduh(file) : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.description_outlined,
                                size: 17,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.namaFile,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  Text(
                                    '${file.tipe} · ${file.ukuranLabel}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_mengunduh == file.id)
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            else
                              Icon(
                                Icons.download_rounded,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  'Ketuk lampiran untuk mengunduh dan membukanya.',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                ),
              ],
            ),
    );
  }
}

class _ActionDock extends StatelessWidget {
  const _ActionDock({required this.detail});

  final PermintaanDetail detail;

  Future<void> _mulai(BuildContext context) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<PermintaanDetailProvider>(),
        child: const _StartSheet(),
      ),
    );
    if (berhasil == true && context.mounted) {
      _sukses(context, 'Permintaan mulai dikerjakan.');
    }
  }

  Future<void> _progres(BuildContext context) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<PermintaanDetailProvider>(),
        child: const _ProgressSheet(),
      ),
    );
    if (berhasil == true && context.mounted) {
      _sukses(context, 'Progres berhasil dicatat.');
    }
  }

  Future<void> _selesai(BuildContext context) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<PermintaanDetailProvider>(),
        child: const _FinishSheet(),
      ),
    );
    if (berhasil == true && context.mounted) {
      _sukses(context, 'Permintaan telah diselesaikan.');
    }
  }

  Future<void> _verifikasi(BuildContext context) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<PermintaanDetailProvider>(),
        child: const _VerifikasiSheet(),
      ),
    );
    if (berhasil == true && context.mounted) {
      _sukses(context, 'Permintaan berhasil diverifikasi.');
    }
  }

  Future<void> _tolak(BuildContext context) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: context.read<PermintaanDetailProvider>(),
        child: const _TolakSheet(),
      ),
    );
    if (berhasil == true && context.mounted) {
      _sukses(context, 'Permintaan ditolak.');
    }
  }

  Future<void> _setujui(BuildContext context) async {
    final berhasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiProvider(
        providers: [
          ChangeNotifierProvider.value(
            value: context.read<PermintaanDetailProvider>(),
          ),
          ChangeNotifierProvider.value(
            value: context.read<PilihanProvider>(),
          ),
        ],
        child: _SetujuiSheet(detail: detail),
      ),
    );
    if (berhasil == true && context.mounted) {
      _sukses(context, 'Permintaan disetujui dan developer ditugaskan.');
    }
  }

  Future<void> _ubah(BuildContext context) async {
    final hasil = await Navigator.of(context).push<PermintaanDetail>(
      MaterialPageRoute(
        builder: (_) => PermintaanFormScreen(initial: detail),
      ),
    );
    if (hasil != null && context.mounted) {
      await context.read<PermintaanDetailProvider>().load(detail.permintaan.id);
      if (context.mounted) _sukses(context, 'Permintaan berhasil diperbarui.');
    }
  }

  Future<void> _hapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus permintaan?'),
        content: const Text(
          'Permintaan akan dihapus dari daftar. Riwayat status tetap tersimpan untuk audit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.hapus();
    if (!context.mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      _sukses(context, prov.actionError ?? 'Gagal menghapus permintaan.');
    }
  }

  void _sukses(BuildContext context, String pesan) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aksi = detail.aksi;
    final tombol = <Widget>[];

    if (aksi.verifikasi) {
      tombol.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _verifikasi(context),
            icon: const Icon(Icons.verified_outlined, size: 18),
            label: const Text(
              'Verifikasi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }
    if (aksi.tolak) {
      if (tombol.isNotEmpty) tombol.add(const SizedBox(width: 8));
      tombol.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _tolak(context),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: const Text(
              'Tolak',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: .4),
              ),
            ),
          ),
        ),
      );
    }
    if (aksi.setujui) {
      tombol.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _setujui(context),
            icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
            label: const Text(
              'Setujui & tugaskan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }
    if (aksi.ubah) {
      tombol.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _ubah(context),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text(
              'Ubah',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }
    if (aksi.hapus) {
      if (tombol.isNotEmpty) tombol.add(const SizedBox(width: 8));
      tombol.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _hapus(context),
            icon: const Icon(Icons.delete_outline_rounded, size: 18),
            label: const Text(
              'Hapus',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: .4),
              ),
            ),
          ),
        ),
      );
    }
    if (aksi.kerjakan) {
      tombol.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _mulai(context),
            icon: const Icon(Icons.play_arrow_rounded, size: 19),
            label: const Text(
              'Kerjakan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }
    if (aksi.tambahProgres) {
      if (tombol.isNotEmpty) tombol.add(const SizedBox(width: 8));
      tombol.add(
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _progres(context),
            icon: const Icon(Icons.percent_rounded, size: 18),
            label: const Text(
              'Progres',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }
    if (aksi.selesai) {
      if (tombol.isNotEmpty) tombol.add(const SizedBox(width: 8));
      tombol.add(
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _selesai(context),
            icon: const Icon(Icons.check_rounded, size: 18),
            label: const Text(
              'Selesai',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 10, 16, 10 + MediaQuery.paddingOf(context).bottom),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(children: tombol),
    );
  }
}

class _VerifikasiSheet extends StatefulWidget {
  const _VerifikasiSheet();

  @override
  State<_VerifikasiSheet> createState() => _VerifikasiSheetState();
}

class _VerifikasiSheetState extends State<_VerifikasiSheet> {
  final _ctrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.verifikasi(catatan: _ctrl.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _error = prov.actionError ?? 'Aksi gagal. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Verifikasi permintaan', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Permintaan akan diteruskan ke tahap persetujuan admin.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              _SheetError(message: _error!),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _ctrl,
              minLines: 2,
              maxLines: 4,
              maxLength: 1000,
              enabled: !_saving,
              decoration: const InputDecoration(
                labelText: 'Catatan verifikasi (opsional)',
                hintText: 'Tambahkan konteks pemeriksaan...',
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: _saving ? null : _kirim,
              icon: _saving
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.verified_outlined, size: 18),
              label: Text(_saving ? 'Menyimpan...' : 'Verifikasi permintaan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TolakSheet extends StatefulWidget {
  const _TolakSheet();

  @override
  State<_TolakSheet> createState() => _TolakSheetState();
}

class _TolakSheetState extends State<_TolakSheet> {
  final _formKey = GlobalKey<FormState>();
  final _ctrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.tolak(_ctrl.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _error = prov.actionError ?? 'Aksi gagal. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tolak permintaan', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Alasan penolakan wajib diisi agar pemohon dapat memperbaiki usulan.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                _SheetError(message: _error!),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _ctrl,
                minLines: 3,
                maxLines: 5,
                maxLength: 1000,
                enabled: !_saving,
                decoration: const InputDecoration(
                  labelText: 'Alasan penolakan *',
                  hintText: 'Jelaskan alasan agar pemohon dapat memperbaiki...',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Alasan penolakan wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _saving ? null : _kirim,
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                ),
                icon: _saving
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.close_rounded, size: 18),
                label: Text(_saving ? 'Menyimpan...' : 'Tolak permintaan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SetujuiSheet extends StatefulWidget {
  const _SetujuiSheet({required this.detail});

  final PermintaanDetail detail;

  @override
  State<_SetujuiSheet> createState() => _SetujuiSheetState();
}

class _SetujuiSheetState extends State<_SetujuiSheet> {
  final _ctrl = TextEditingController();
  String? _prioritas;
  int? _developer;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PilihanProvider>().load();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (_prioritas == null || _developer == null) {
      setState(() => _error = 'Pilih prioritas dan developer terlebih dahulu.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.setujui(
      prioritas: _prioritas!,
      developerId: _developer!,
      catatan: _ctrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _error = prov.actionError ?? 'Aksi gagal. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pilihan = context.watch<PilihanProvider>();
    final prioritas = pilihan.data?.prioritas ?? const <Opsi>[];
    final developers = widget.detail.pilihanPenugasan;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Setujui & tugaskan', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Tetapkan prioritas dan developer sebelum menyetujui.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              _SheetError(message: _error!),
              const SizedBox(height: 12),
            ],
            if (pilihan.loading && pilihan.data == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: LinearProgressIndicator(minHeight: 3),
              )
            else ...[
              DropdownButtonFormField<String>(
                initialValue: _prioritas,
                decoration: const InputDecoration(labelText: 'Prioritas *'),
                items: [
                  for (final opsi in prioritas)
                    DropdownMenuItem(
                        value: opsi.value, child: Text(opsi.label)),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _prioritas = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _developer,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Developer *'),
                items: [
                  for (final dev in developers)
                    DropdownMenuItem(
                      value: dev.id,
                      child: Text(
                        '${dev.nama} · ${dev.tugasAktif} tugas aktif',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _developer = value),
              ),
              if (developers.isEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Belum ada developer yang dapat ditugaskan.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _ctrl,
                minLines: 2,
                maxLines: 4,
                maxLength: 1000,
                enabled: !_saving,
                decoration: const InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: 'Konteks persetujuan...',
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _saving ? null : _kirim,
                icon: _saving
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.assignment_turned_in_outlined,
                        size: 18,
                      ),
                label: Text(_saving ? 'Menyimpan...' : 'Setujui & tugaskan'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StartSheet extends StatefulWidget {
  const _StartSheet();

  @override
  State<_StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends State<_StartSheet> {
  final _ctrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.kerjakan(catatan: _ctrl.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _error = prov.actionError ?? 'Aksi gagal. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Mulai kerjakan', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Status berubah menjadi Dikerjakan. Tambahkan catatan bila perlu.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              _SheetError(message: _error!),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _ctrl,
              minLines: 2,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                hintText: 'Rencana atau hal yang perlu diketahui...',
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _saving ? null : _kirim,
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Mulai kerjakan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressSheet extends StatefulWidget {
  const _ProgressSheet();

  @override
  State<_ProgressSheet> createState() => _ProgressSheetState();
}

class _ProgressSheetState extends State<_ProgressSheet> {
  final _formKey = GlobalKey<FormState>();
  final _catatanCtrl = TextEditingController();
  final _persenCtrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _catatanCtrl.dispose();
    _persenCtrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final persen = _persenCtrl.text.trim().isEmpty
        ? null
        : int.tryParse(_persenCtrl.text.trim());
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.tambahProgres(
      _catatanCtrl.text.trim(),
      persentase: persen,
    );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _error = prov.actionError ?? 'Aksi gagal. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tambah progres', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Catatan ini masuk ke riwayat pekerjaan.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                _SheetError(message: _error!),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _catatanCtrl,
                minLines: 2,
                maxLines: 4,
                maxLength: 2000,
                enabled: !_saving,
                decoration: const InputDecoration(
                  labelText: 'Catatan progres',
                  hintText: 'Apa yang sudah selesai?',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Catatan progres wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _persenCtrl,
                keyboardType: TextInputType.number,
                enabled: !_saving,
                decoration: const InputDecoration(
                  labelText: 'Persentase (opsional)',
                  suffixText: '%',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final n = int.tryParse(v.trim());
                  if (n == null || n < 0 || n > 100) {
                    return 'Masukkan angka 0 sampai 100.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _saving ? null : _kirim,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Simpan progres'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FinishSheet extends StatefulWidget {
  const _FinishSheet();

  @override
  State<_FinishSheet> createState() => _FinishSheetState();
}

class _FinishSheetState extends State<_FinishSheet> {
  final _formKey = GlobalKey<FormState>();
  final _ctrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final prov = context.read<PermintaanDetailProvider>();
    final ok = await prov.selesaikan(_ctrl.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _saving = false;
      _error = prov.actionError ?? 'Aksi gagal. Coba lagi.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tandai selesai', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Permintaan akan masuk ke status akhir Selesai.',
                style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
              const SizedBox(height: 16),
              if (_error != null) ...[
                _SheetError(message: _error!),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _ctrl,
                minLines: 3,
                maxLines: 5,
                maxLength: 2000,
                enabled: !_saving,
                decoration: const InputDecoration(
                  labelText: 'Catatan penyelesaian',
                  hintText: 'Ringkas hasil dan pengujian...',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Catatan penyelesaian wajib diisi.'
                    : null,
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _saving ? null : _kirim,
                icon: _saving
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 18),
                label: Text(_saving ? 'Menyimpan...' : 'Tandai selesai'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetError extends StatelessWidget {
  const _SheetError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 17,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
