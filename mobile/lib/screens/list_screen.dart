import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_ringkasan.dart';
import '../providers/providers_server_permintaan.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/format.dart';
import '../widgets/widgets.dart';
import 'permintaan_form_screen.dart';
import 'screen_detail.dart';
import 'settings_screen.dart';

/// Daftar permintaan dengan pencarian, filter status, dan kartu.
class PermintaanListScreen extends StatefulWidget {
  const PermintaanListScreen({super.key});

  @override
  State<PermintaanListScreen> createState() => _PermintaanListScreenState();
}

class _PermintaanListScreenState extends State<PermintaanListScreen> {
  final _scrollCtrl = ScrollController();
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  static const _statuses = [
    ('', 'Semua'),
    ('diajukan', 'Diajukan'),
    ('diverifikasi', 'Diverifikasi'),
    ('ditolak', 'Ditolak'),
    ('disetujui', 'Disetujui'),
    ('dikerjakan', 'Dikerjakan'),
    ('selesai', 'Selesai'),
  ];

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PermintaanProvider>().refresh();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollCtrl
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 220) {
      context.read<PermintaanProvider>().loadMore();
    }
  }

  void _cari(String nilai) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      context.read<PermintaanProvider>().refresh(query: nilai);
    });
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda perlu masuk kembali untuk melihat permintaan yang ditugaskan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.read<AuthProvider>().logout();
  }

  Future<void> _openSettings() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ServerSettingsScreen()),
    );
  }

  Future<void> _bukaForm() async {
    final hasil = await Navigator.of(context).push<PermintaanDetail>(
      MaterialPageRoute(builder: (_) => const PermintaanFormScreen()),
    );
    if (!mounted || hasil == null) return;
    await context.read<PermintaanProvider>().refresh();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PermintaanDetailScreen(id: hasil.permintaan.id),
      ),
    );
    if (mounted) {
      await context.read<PermintaanProvider>().refresh();
    }
  }

  Future<void> _bukaFilter() async {
    final pilihan = context.read<PilihanProvider>();
    await pilihan.load();
    if (!mounted) return;
    final prov = context.read<PermintaanProvider>();
    final hasil = await showModalBottomSheet<FilterValue>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: pilihan,
        child: FilterSheet(
          awal: FilterValue(
            prioritas: prov.prioritasFilter,
            opd: prov.opdFilter,
            developer: prov.developerFilter,
          ),
          admin: context.read<AuthProvider>().user?.isAdmin ?? false,
        ),
      ),
    );
    if (hasil == null || !mounted) return;
    await prov.refresh(
      status: prov.statusFilter,
      prioritas: hasil.prioritas,
      perangkatDaerahId: hasil.opd,
      developerId: hasil.developer,
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PermintaanProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);
    final namaDepan = (auth.user?.nama ?? '').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navy950,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: const BrandLockup(onDark: true, compact: true, markSize: 30),
        actions: [
          IconButton(
            onPressed: _bukaFilter,
            tooltip: 'Filter lanjutan',
            icon: Badge(
              isLabelVisible: prov.adaFilter,
              smallSize: 7,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
          IconButton(
            onPressed: _openSettings,
            tooltip: 'Pengaturan',
            icon: const Icon(Icons.settings_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'Akun',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (_) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.user?.nama ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      auth.user?.peranLabel ?? '',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('Keluar'),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<PermintaanProvider>().refresh(),
        color: theme.colorScheme.primary,
        child: CustomScrollView(
          controller: _scrollCtrl,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _GreetingHeader(
                nama: namaDepan.isEmpty ? 'Pengguna' : namaDepan,
                total: prov.total,
                memuat: prov.loading && prov.items.isEmpty,
              ),
            ),
            SliverToBoxAdapter(
              child: _SearchBox(
                controller: _searchCtrl,
                onChanged: _cari,
                onClear: () {
                  _searchCtrl.clear();
                  _cari('');
                },
              ),
            ),
            SliverToBoxAdapter(
              child: _StatusFilters(
                statuses: _statuses,
                selected: prov.statusFilter,
                onSelected: (value) {
                  context.read<PermintaanProvider>().refresh(status: value);
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                child: Row(
                  children: [
                    Text(
                      '${prov.total} permintaan',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 11.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (prov.query.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'untuk “${prov.query}”',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (prov.loading && prov.items.isNotEmpty)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 1.8),
                      ),
                  ],
                ),
              ),
            ),
            if (prov.loading && prov.items.isEmpty)
              SliverToBoxAdapter(
                child: Column(
                  children: List.generate(
                    4,
                    (i) => const Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: _SkeletonCard(),
                    ),
                  ),
                ),
              )
            else if (prov.error != null && prov.items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(
                  message: prov.error!,
                  onRetry: () => context.read<PermintaanProvider>().refresh(),
                ),
              )
            else if (prov.items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyView(
                  icon: prov.query.isNotEmpty
                      ? Icons.search_off_rounded
                      : Icons.inbox_outlined,
                  title: prov.query.isNotEmpty
                      ? 'Permintaan tidak ditemukan'
                      : 'Belum ada permintaan',
                  message: prov.query.isNotEmpty
                      ? 'Coba kata kunci lain atau hapus filter status.'
                      : 'Permintaan yang masuk akan muncul di sini.',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = prov.items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PermintaanTile(item: item),
                      );
                    },
                    childCount: prov.items.length,
                  ),
                ),
              ),
            if (prov.items.isNotEmpty && prov.hasMore)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              ),
            if (prov.items.isNotEmpty)
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      floatingActionButton: auth.user?.isOperator == true
          ? FloatingActionButton.extended(
              onPressed: _bukaForm,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Ajukan'),
            )
          : null,
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.nama,
    required this.total,
    required this.memuat,
  });

  final String nama;
  final int total;
  final bool memuat;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 16),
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
            right: -35,
            top: -55,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.cyan400.withValues(alpha: .16),
              ),
            ),
          ),
          Positioned(
            right: 24,
            bottom: -35,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $nama',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: .62),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                memuat ? 'Memuat ringkasan...' : '$total permintaan',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.1,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 15,
                    color: AppColors.cyan400,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Kelola antrean dan detail pekerjaan',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .7),
                      fontSize: 10.5,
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

class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => TextField(
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari nomor atau judul...',
            prefixIcon: const Icon(Icons.search_rounded, size: 21),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: onClear,
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
            filled: true,
            fillColor: theme.colorScheme.surface,
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide:
                  BorderSide(color: theme.colorScheme.primary, width: 1.6),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({
    required this.statuses,
    required this.selected,
    required this.onSelected,
  });

  final List<(String, String)> statuses;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: statuses.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final (value, label) = statuses[index];
          final aktif = value == selected;
          return ChoiceChip(
            label: Text(label),
            selected: aktif,
            showCheckmark: false,
            onSelected: (_) => onSelected(value),
            labelStyle: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: aktif
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            selectedColor: theme.colorScheme.primary,
            backgroundColor: theme.colorScheme.surface,
            side: BorderSide(
              color: aktif
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            visualDensity: VisualDensity.compact,
          );
        },
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = theme.colorScheme.surfaceContainerHighest;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _bar(base, 74, 18),
              const Spacer(),
              _bar(base, 58, 18),
            ],
          ),
          const SizedBox(height: 12),
          _bar(base, double.infinity, 16),
          const SizedBox(height: 8),
          _bar(base, 190, 11),
          const SizedBox(height: 12),
          _bar(base, 150, 11),
        ],
      ),
    );
  }

  Widget _bar(Color color, double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
      );
}

/// Kartu item permintaan.
class PermintaanTile extends StatelessWidget {
  const PermintaanTile({super.key, required this.item});

  final Permintaan item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gelap = theme.brightness == Brightness.dark;
    final warnaStatus = statusColor(context, item.status);
    final target = formatTanggal(item.targetTanggal);

    return Semantics(
      button: true,
      label: '${item.judul}, ${item.statusLabel}, ${item.opd}, target $target',
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            final berubah = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => PermintaanDetailScreen(id: item.id),
              ),
            );
            if (berubah == true && context.mounted) {
              await context.read<PermintaanProvider>().refresh();
            }
          },
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      item.nomor,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 9.5,
                        color: theme.colorScheme.onSurfaceVariant,
                        letterSpacing: .1,
                      ),
                    ),
                    const Spacer(),
                    StatusBadge(
                      label: item.statusLabel,
                      color: warnaStatus,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  item.judul,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.apartment_rounded,
                      size: 14,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.opd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    if (item.prioritas != null) ...[
                      StatusBadge(
                        label: item.prioritas!,
                        color: prioritasColor(item.prioritas),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Icon(
                      item.overdue
                          ? Icons.warning_amber_rounded
                          : Icons.event_outlined,
                      size: 13,
                      color: item.overdue
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Target $target',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10.5,
                          color: item.overdue
                              ? theme.colorScheme.error
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight:
                              item.overdue ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color:
                            gelap ? AppColors.darkSurface3 : AppColors.navy100,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: gelap ? Colors.white : AppColors.navy700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
