import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_ringkasan.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Formulir tambah/ubah pengguna untuk admin.
class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key, this.initial});

  final User? initial;

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _namaCtrl = TextEditingController(text: widget.initial?.nama);
  late final _usernameCtrl =
      TextEditingController(text: widget.initial?.username);
  late final _emailCtrl = TextEditingController(text: widget.initial?.email);
  final _passwordCtrl = TextEditingController();

  late String? _peran = widget.initial?.peran;
  late int? _opdId = widget.initial?.opdId;
  bool _obscure = true;
  bool _saving = false;
  String? _error;
  Map<String, String> _fieldErrors = {};

  bool get _ubah => widget.initial != null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PilihanProvider>().load();
    });
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  String? _err(String field) => _fieldErrors[field];

  void _bersihkan(String field) {
    if (_fieldErrors.containsKey(field)) {
      setState(() => _fieldErrors = Map.of(_fieldErrors)..remove(field));
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = {};
    });
    try {
      final user = await context.read<ApiService>().simpanPengguna(
            id: widget.initial?.id,
            nama: _namaCtrl.text,
            username: _usernameCtrl.text,
            email: _emailCtrl.text,
            peran: _peran!,
            perangkatDaerahId: _opdId,
            password: _passwordCtrl.text,
          );
      if (!mounted) return;
      Navigator.of(context).pop(user);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.unauthorized) {
        await context.read<AuthProvider>().forceSessionExpired();
        return;
      }
      setState(() {
        _saving = false;
        _error = e.message;
        _fieldErrors = e.errors;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan pengguna. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pilihan = context.watch<PilihanProvider>();
    final theme = Theme.of(context);
    final data = pilihan.data;

    return Scaffold(
      appBar: AppBar(
        title: Text(_ubah ? 'Ubah pengguna' : 'Tambah pengguna'),
        actions: [
          IconButton(
            onPressed: _saving ? null : _simpan,
            tooltip: 'Simpan',
            icon: const Icon(Icons.save_outlined),
          ),
        ],
      ),
      body: data == null
          ? Center(
              child: pilihan.error == null
                  ? const CircularProgressIndicator()
                  : ErrorView(
                      message: pilihan.error!,
                      onRetry: () =>
                          context.read<PilihanProvider>().load(paksa: true),
                    ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
                children: [
                  if (_error != null) ...[
                    _FormError(message: _error!),
                    const SizedBox(height: 12),
                  ],
                  SectionCard(
                    title: 'Identitas pengguna',
                    icon: Icons.badge_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _namaCtrl,
                          enabled: !_saving,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Nama lengkap *',
                            errorText: _err('nama'),
                          ),
                          onChanged: (_) => _bersihkan('nama'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _usernameCtrl,
                          enabled: !_saving,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: 'Username *',
                            hintText: 'huruf, angka, - atau _',
                            errorText: _err('username'),
                          ),
                          onChanged: (_) => _bersihkan('username'),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Username wajib diisi.';
                            }
                            if (!RegExp(r'^[a-zA-Z0-9_-]+$')
                                .hasMatch(v.trim())) {
                              return 'Gunakan huruf, angka, - atau _.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailCtrl,
                          enabled: !_saving,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Email *',
                            errorText: _err('email'),
                          ),
                          onChanged: (_) => _bersihkan('email'),
                          validator: (v) {
                            final email = v?.trim() ?? '';
                            if (email.isEmpty) return 'Email wajib diisi.';
                            if (!email.contains('@') || !email.contains('.')) {
                              return 'Format email tidak valid.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordCtrl,
                          enabled: !_saving,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            labelText: _ubah
                                ? 'Password baru (opsional)'
                                : 'Password *',
                            helperText: 'Minimal 8 karakter.',
                            errorText: _err('password'),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _obscure = !_obscure),
                              icon: Icon(
                                _obscure
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 19,
                              ),
                            ),
                          ),
                          onChanged: (_) => _bersihkan('password'),
                          validator: (v) {
                            final password = v ?? '';
                            if (!_ubah && password.isEmpty) {
                              return 'Password wajib diisi.';
                            }
                            if (password.isNotEmpty && password.length < 8) {
                              return 'Password minimal 8 karakter.';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  SectionCard(
                    title: 'Peran dan penempatan',
                    icon: Icons.admin_panel_settings_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          initialValue: _peran,
                          decoration: InputDecoration(
                            labelText: 'Peran *',
                            errorText: _err('peran'),
                          ),
                          items: [
                            for (final opsi in data.peran)
                              DropdownMenuItem(
                                value: opsi.value,
                                child: Text(opsi.label),
                              ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) {
                                  setState(() => _peran = value);
                                  _bersihkan('peran');
                                },
                          validator: (v) =>
                              v == null ? 'Peran wajib dipilih.' : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<int?>(
                          initialValue: _opdId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _peran == 'operator'
                                ? 'Perangkat daerah *'
                                : 'Perangkat daerah',
                            errorText: _err('perangkat_daerah_id'),
                          ),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('Tidak terhubung'),
                            ),
                            for (final opd in data.perangkatDaerah)
                              DropdownMenuItem<int?>(
                                value: opd.id,
                                child: Text(
                                  opd.nama,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) {
                                  setState(() => _opdId = value);
                                  _bersihkan('perangkat_daerah_id');
                                },
                          validator: (v) => _peran == 'operator' && v == null
                              ? 'Operator wajib terhubung ke perangkat daerah.'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: data == null
          ? null
          : Container(
              padding: EdgeInsets.fromLTRB(
                16,
                10,
                16,
                10 + MediaQuery.paddingOf(context).bottom,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: FilledButton.icon(
                onPressed: _saving ? null : _simpan,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_rounded, size: 19),
                label: Text(_saving ? 'Menyimpan...' : 'Simpan pengguna'),
              ),
            ),
    );
  }
}

class _FormError extends StatelessWidget {
  const _FormError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 17,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
