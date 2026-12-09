import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/providers_server_permintaan.dart';
import '../providers/theme_provider.dart';
import '../services/services.dart';
import '../theme/app_theme.dart';

/// Pengaturan tampilan dan alamat server.
class ServerSettingsScreen extends StatefulWidget {
  const ServerSettingsScreen({super.key});

  @override
  State<ServerSettingsScreen> createState() => _ServerSettingsScreenState();
}

class _ServerSettingsScreenState extends State<ServerSettingsScreen> {
  late final TextEditingController _urlCtrl;
  final _formKey = GlobalKey<FormState>();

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

  Future<void> _save({bool test = false}) async {
    if (!_formKey.currentState!.validate()) return;
    final server = context.read<ServerProvider>();
    final err = await server.saveBaseUrl(_urlCtrl.text);
    if (!mounted) return;
    if (err != null) {
      _pesan(err, error: true);
      return;
    }
    if (!test) {
      _pesan('Alamat server disimpan.');
      return;
    }
    await server.testConnection();
    if (!mounted) return;
    if (server.testMessage != null) {
      _pesan(server.testMessage!, error: server.testOk != true);
    }
  }

  Future<void> _reset() async {
    final server = context.read<ServerProvider>();
    const nilai = ServerConfigService.defaultBaseUrl;
    _urlCtrl.text = nilai;
    await server.saveBaseUrl(nilai);
    server.resetTest();
    if (mounted) setState(() {});
    _pesan('Alamat server dikembalikan ke default emulator.');
  }

  void _pesan(String pesan, {bool error = false}) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          backgroundColor: error
              ? theme.colorScheme.error
              : (theme.brightness == Brightness.dark
                  ? AppColors.darkSurface3
                  : AppColors.navy950),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final server = context.watch<ServerProvider>();
    final tema = context.watch<ThemeProvider>();
    final theme = Theme.of(context);
    final gelap = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _SettingsCard(
              title: 'Tampilan',
              subtitle: 'Pilih tema yang nyaman untuk mata Anda.',
              icon: Icons.dark_mode_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded, size: 17),
                          label: Text('Sistem'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined, size: 17),
                          label: Text('Terang'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined, size: 17),
                          label: Text('Gelap'),
                        ),
                      ],
                      selected: {tema.mode},
                      onSelectionChanged: (pilihan) => tema.atur(pilihan.first),
                      style: ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        textStyle: WidgetStatePropertyAll(
                          theme.textTheme.labelMedium?.copyWith(fontSize: 11.5),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Tema ${tema.label.toLowerCase()}.',
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Server API',
              subtitle:
                  'Emulator memakai 10.0.2.2. Perangkat fisik memakai IP LAN komputer server.',
              icon: Icons.dns_outlined,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _urlCtrl,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      labelText: 'Base URL API',
                      hintText: 'http://10.0.2.2:8000/api',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Base URL wajib diisi.';
                      }
                      if (!ServerConfigService.isValidUrl(v)) {
                        return 'Gunakan alamat http:// atau https:// yang valid.';
                      }
                      return null;
                    },
                    onChanged: (_) =>
                        context.read<ServerProvider>().resetTest(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: server.testing ? null : () => _save(),
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Simpan alamat'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: server.testing ? null : () => _save(test: true),
                    icon: server.testing
                        ? const SizedBox(
                            width: 17,
                            height: 17,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi_tethering_rounded, size: 18),
                    label: Text(
                      server.testing
                          ? 'Menguji koneksi...'
                          : 'Simpan & uji koneksi',
                    ),
                  ),
                  if (server.testMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: server.testOk == true
                            ? (gelap
                                ? AppColors.successSoft
                                : AppColors.successSoft)
                            : theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            server.testOk == true
                                ? Icons.check_circle_outline_rounded
                                : Icons.error_outline_rounded,
                            size: 18,
                            color: server.testOk == true
                                ? (gelap
                                    ? AppColors.success
                                    : AppColors.success)
                                : theme.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              server.testMessage!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11.5,
                                color: server.testOk == true
                                    ? (gelap
                                        ? AppColors.success
                                        : const Color(0xFF065F46))
                                    : theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restore_rounded, size: 17),
                    label: const Text('Kembalikan ke default emulator'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'S3PAPD 1.1 · Diskominfo Lampung Utara',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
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
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(title, style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
