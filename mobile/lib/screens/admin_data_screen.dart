import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_admin.dart';
import '../providers/providers_ringkasan.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_mark.dart';
import '../widgets/widgets.dart';
import 'opd_form_screen.dart';
import 'user_form_screen.dart';

/// Master data admin: pengguna dan perangkat daerah.
class AdminDataScreen extends StatefulWidget {
  const AdminDataScreen({super.key});

  @override
  State<AdminDataScreen> createState() => _AdminDataScreenState();
}

class _AdminDataScreenState extends State<AdminDataScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    _tabs.addListener(() {
      if (mounted && !_tabs.indexIsChanging) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PenggunaProvider>().refresh();
      context.read<PerangkatDaerahProvider>().refresh();
      context.read<PilihanProvider>().load();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _tambah() async {
    if (_tabs.index == 0) {
      final hasil = await Navigator.of(context).push<User>(
        MaterialPageRoute(builder: (_) => const UserFormScreen()),
      );
      if (hasil != null && mounted) {
        await context.read<PenggunaProvider>().refresh();
      }
    } else {
      final hasil = await Navigator.of(context).push<PerangkatDaerahItem>(
        MaterialPageRoute(builder: (_) => const OpdFormScreen()),
      );
      if (hasil != null && mounted) {
        await context.read<PerangkatDaerahProvider>().refresh();
        await context.read<PilihanProvider>().load(paksa: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.navy950,
        foregroundColor: Colors.white,
        titleSpacing: 16,
        title: const BrandLockup(onDark: true, compact: true, markSize: 30),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: AppColors.cyan400,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Pengguna'),
            Tab(text: 'Perangkat daerah'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              if (_tabs.index == 0) {
                context.read<PenggunaProvider>().refresh();
              } else {
                context.read<PerangkatDaerahProvider>().refresh();
              }
            },
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [_UsersTab(), _OpdTab()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambah,
        icon: const Icon(Icons.add_rounded),
        label: Text(_tabs.index == 0 ? 'Pengguna' : 'OPD'),
      ),
    );
  }
}

class _UsersTab extends StatefulWidget {
  const _UsersTab();

  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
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
        _scrollCtrl.position.maxScrollExtent - 160) {
      context.read<PenggunaProvider>().loadMore();
    }
  }

  void _cari(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) context.read<PenggunaProvider>().refresh(query: value);
    });
  }

  Future<void> _edit(User user) async {
    final hasil = await Navigator.of(context).push<User>(
      MaterialPageRoute(builder: (_) => UserFormScreen(initial: user)),
    );
    if (hasil != null && mounted) {
      await context.read<PenggunaProvider>().refresh();
    }
  }

  Future<void> _hapus(User user) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus ${user.nama}?'),
        content: const Text(
          'Pengguna akan dihapus permanen. Pengguna dengan permintaan terkait tidak dapat dihapus.',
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
    if (yakin != true || !mounted) return;
    final api = context.read<ApiService>();
    final auth = context.read<AuthProvider>();
    try {
      await api.hapusPengguna(user.id);
      if (!mounted) return;
      await context.read<PenggunaProvider>().refresh();
      if (mounted) _pesan('Pengguna berhasil dihapus.');
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await auth.forceSessionExpired();
      } else if (mounted) {
        _pesan(e.message);
      }
    } catch (_) {
      if (mounted) _pesan('Gagal menghapus pengguna.');
    }
  }

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PenggunaProvider>();
    final auth = context.watch<AuthProvider>();
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => context.read<PenggunaProvider>().refresh(),
      child: CustomScrollView(
        controller: _scrollCtrl,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _cari,
                decoration: InputDecoration(
                  hintText: 'Cari nama, username, atau email...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 21),
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            _cari('');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Text(
                '${prov.total} pengguna',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ),
          ),
          if (prov.loading && prov.items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (prov.error != null && prov.items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorView(
                message: prov.error!,
                onRetry: () => context.read<PenggunaProvider>().refresh(),
              ),
            )
          else if (prov.items.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                icon: Icons.people_outline_rounded,
                title: 'Belum ada pengguna',
                message: 'Tambahkan pengguna melalui tombol di bawah.',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 90),
              sliver: SliverList.builder(
                itemCount: prov.items.length,
                itemBuilder: (context, index) {
                  final user = prov.items[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _UserCard(
                      user: user,
                      bisaHapus: user.id != auth.user?.id,
                      onEdit: () => _edit(user),
                      onHapus: () => _hapus(user),
                    ),
                  );
                },
              ),
            ),
          if (prov.items.isNotEmpty && prov.hasMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 90),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({
    required this.user,
    required this.bisaHapus,
    required this.onEdit,
    required this.onHapus,
  });

  final User user;
  final bool bisaHapus;
  final VoidCallback onEdit;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inisial = user.nama.trim().isEmpty
        ? '?'
        : user.nama.trim().substring(0, 1).toUpperCase();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Text(
              inisial,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(fontSize: 12.5),
                ),
                Text(
                  '@${user.username} · ${user.peranLabel}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                ),
                if (user.opdNama != null)
                  Text(
                    user.opdNama!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Aksi pengguna',
            onSelected: (value) {
              if (value == 'edit') onEdit();
              if (value == 'hapus') onHapus();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Ubah')),
              if (bisaHapus)
                const PopupMenuItem(value: 'hapus', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }
}

class _OpdTab extends StatelessWidget {
  const _OpdTab();

  Future<void> _edit(BuildContext context, PerangkatDaerahItem opd) async {
    final hasil = await Navigator.of(context).push<PerangkatDaerahItem>(
      MaterialPageRoute(builder: (_) => OpdFormScreen(initial: opd)),
    );
    if (hasil != null && context.mounted) {
      await context.read<PerangkatDaerahProvider>().refresh();
      if (context.mounted) {
        await context.read<PilihanProvider>().load(paksa: true);
      }
    }
  }

  Future<void> _hapus(BuildContext context, PerangkatDaerahItem opd) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hapus ${opd.nama}?'),
        content: const Text(
          'OPD dengan pengguna atau permintaan terkait tidak dapat dihapus.',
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
    final api = context.read<ApiService>();
    final auth = context.read<AuthProvider>();
    try {
      await api.hapusPerangkatDaerah(opd.id);
      if (!context.mounted) return;
      await context.read<PerangkatDaerahProvider>().refresh();
      if (context.mounted) {
        await context.read<PilihanProvider>().load(paksa: true);
        if (context.mounted) {
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              const SnackBar(content: Text('Perangkat daerah dihapus.')),
            );
        }
      }
    } on ApiException catch (e) {
      if (e.unauthorized) {
        await auth.forceSessionExpired();
      } else if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(content: Text('Gagal menghapus perangkat daerah.')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PerangkatDaerahProvider>();
    final theme = Theme.of(context);
    return RefreshIndicator(
      onRefresh: () => context.read<PerangkatDaerahProvider>().refresh(),
      child: prov.loading && prov.items.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : prov.error != null && prov.items.isEmpty
              ? ErrorView(
                  message: prov.error!,
                  onRetry: () =>
                      context.read<PerangkatDaerahProvider>().refresh(),
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                  itemCount: prov.items.length,
                  itemBuilder: (context, index) {
                    final opd = prov.items[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                Icons.apartment_rounded,
                                size: 19,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    opd.nama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall
                                        ?.copyWith(fontSize: 12.5),
                                  ),
                                  Text(
                                    '${opd.kode} · ${opd.jenisLabel}',
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(fontSize: 9.5),
                                  ),
                                  Text(
                                    '${opd.jumlahPengguna} pengguna · ${opd.jumlahPermintaan} permintaan',
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(fontSize: 9.5),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Aksi OPD',
                              onSelected: (value) {
                                if (value == 'edit') _edit(context, opd);
                                if (value == 'hapus') _hapus(context, opd);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                    value: 'edit', child: Text('Ubah')),
                                PopupMenuItem(
                                    value: 'hapus', child: Text('Hapus')),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
