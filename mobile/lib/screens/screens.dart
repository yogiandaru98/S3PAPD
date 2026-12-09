import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../providers/providers.dart';
import '../providers/providers_server_permintaan.dart';
import '../widgets/widgets.dart';
import '../widgets/format.dart';
import 'screen_detail.dart';

/// Layar login: username/email + password, tombol pengaturan server.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<AuthProvider>().login(
          _usernameCtrl.text.trim(),
          _passwordCtrl.text,
        );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login berhasil.')),
      );
    }
  }

  Future<void> _openServerSettings() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ServerSettingsScreen()),
    );
    if (mounted) setState(() {}); // tampilkan base URL terbaru
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final server = context.watch<ServerProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.account_balance,
                        size: 56, color: theme.colorScheme.primary),
                    const SizedBox(height: 8),
                    Text(
                      'S3PAPD',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Permintaan Pengembangan Aplikasi Perangkat Daerah',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _usernameCtrl,
                      autofillHints: const [AutofillHints.username],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Username atau Email',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Username atau email wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscure,
                      autofillHints: const [AutofillHints.password],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Password wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    if (auth.error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        auth.error!,
                        style: TextStyle(color: theme.colorScheme.error),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: auth.loading ? null : _submit,
                      icon: const Icon(Icons.login),
                      label: const Text('Masuk'),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _openServerSettings,
                      icon: const Icon(Icons.dns_outlined),
                      label: const Text(
                        'Pengaturan Server',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      'Server: ${server.baseUrl}',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Layar pengaturan server: base URL + uji koneksi.
class ServerSettingsScreen extends StatefulWidget {
  const ServerSettingsScreen({super.key});

  @override
  State<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends State<ServerSettingsScreen> {
  late final TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(
      text: context.read<ServerProvider>().baseUrl,
    );
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final err = await context.read<ServerProvider>().saveBaseUrl(_urlCtrl.text);
    if (err != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err)),
      );
    }
  }

  Future<void> _test() async {
    final err = await context.read<ServerProvider>().saveBaseUrl(_urlCtrl.text);
    if (err != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
      return;
    }
    if (!mounted) return;
    await context.read<ServerProvider>().testConnection();
  }

  Future<void> _resetDefault() async {
    _urlCtrl.text = ServerConfigService.defaultBaseUrl;
    final server = context.read<ServerProvider>();
    await server.saveBaseUrl(ServerConfigService.defaultBaseUrl);
    server.resetTest();
  }

  @override
  Widget build(BuildContext context) {
    final server = context.watch<ServerProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Server')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _urlCtrl,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Base URL API',
                hintText: 'http://10.0.2.2:8000/api',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
                helperText: 'Emulator: http://10.0.2.2:8000/api\n'
                    'Perangkat fisik: http://<IP-LAN-komputer>:8000/api',
              ),
              onChanged: (_) => context.read<ServerProvider>().resetTest(),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: server.testing ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: server.testing ? null : _test,
              icon: server.testing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.wifi_tethering),
              label: Text(server.testing ? 'Menguji...' : 'Uji Koneksi'),
            ),
            if (server.testMessage != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    (server.testOk ?? false)
                        ? Icons.check_circle
                        : Icons.error_outline,
                    color: (server.testOk ?? false)
                        ? Colors.green
                        : theme.colorScheme.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(server.testMessage!)),
                ],
              ),
            ],
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: _resetDefault,
              icon: const Icon(Icons.restore),
              label: const Text('Kembalikan ke Default (Emulator)'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Layar daftar permintaan: badge status, filter, pull-to-refresh, retry.
class PermintaanListScreen extends StatefulWidget {
  const PermintaanListScreen({super.key});

  @override
  State<PermintaanListScreen> createState() => _PermintaanListScreenState();
}

class _PermintaanListScreenState extends State<PermintaanListScreen> {
  final _scrollCtrl = ScrollController();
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
    _scrollCtrl
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      context.read<PermintaanProvider>().loadMore();
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Anda yakin ingin keluar dari akun ini?'),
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
    if (ok != true) return;
    if (!mounted) return;
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<PermintaanProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Permintaan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.dns_outlined),
            tooltip: 'Pengaturan server',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (_) => const ServerSettingsScreen()),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Akun',
            onSelected: (v) {
              if (v == 'logout') _logout();
            },
            itemBuilder: (_) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      auth.user?.nama ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      auth.user?.peranLabel ?? '',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text('Logout'),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final (value, label) in _statuses)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: prov.statusFilter == value,
                      onSelected: (selected) {
                        if (selected) {
                          context.read<PermintaanProvider>().refresh(status: value);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      body: _Body(prov: prov, ctrl: _scrollCtrl),
      floatingActionButton: prov.items.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => context.read<PermintaanProvider>().refresh(),
              icon: const Icon(Icons.refresh),
              label: const Text('Muat Ulang'),
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.prov, required this.ctrl});

  final PermintaanProvider prov;
  final ScrollController ctrl;

  @override
  Widget build(BuildContext context) {
    if (prov.loading && prov.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (prov.error != null && prov.items.isEmpty) {
      return ErrorView(
        message: prov.error!,
        onRetry: () => prov.refresh(),
      );
    }
    if (prov.items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => prov.refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 120),
            EmptyView(message: 'Belum ada permintaan untuk ditampilkan.'),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => prov.refresh(),
      child: ListView.separated(
        controller: ctrl,
        itemCount: prov.items.length + (prov.hasMore ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, i) {
          if (i >= prov.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final item = prov.items[i];
          return PermintaanTile(item: item);
        },
      ),
    );
  }
}

/// Kartu item permintaan di daftar.
class PermintaanTile extends StatelessWidget {
  const PermintaanTile({super.key, required this.item});

  final Permintaan item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PermintaanDetailScreen(id: item.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.judul,
                      style: theme.textTheme.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  StatusBadge(
                    label: item.statusLabel,
                    color: statusColor(context, item.status),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.nomor,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.apartment, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(item.opd, style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.event, size: 14),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Target: ${formatTanggal(item.targetTanggal)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: item.overdue ? Colors.red : null,
                        fontWeight: item.overdue ? FontWeight.w600 : null,
                      ),
                    ),
                  ),
                  if (item.prioritas != null)
                    StatusBadge(
                      label: item.prioritas!,
                      color: prioritasColor(item.prioritas),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
