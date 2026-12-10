import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_ringkasan.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Formulir tambah/ubah perangkat daerah untuk admin.
class OpdFormScreen extends StatefulWidget {
  const OpdFormScreen({super.key, this.initial});

  final PerangkatDaerahItem? initial;

  @override
  State<OpdFormScreen> createState() => _OpdFormScreenState();
}

class _OpdFormScreenState extends State<OpdFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _namaCtrl = TextEditingController(text: widget.initial?.nama);
  late final _kodeCtrl = TextEditingController(text: widget.initial?.kode);

  late String? _jenis = widget.initial?.jenis;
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
    _kodeCtrl.dispose();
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
      final opd = await context.read<ApiService>().simpanPerangkatDaerah(
            id: widget.initial?.id,
            nama: _namaCtrl.text,
            kode: _kodeCtrl.text,
            jenis: _jenis!,
          );
      if (!mounted) return;
      Navigator.of(context).pop(opd);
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
        _error =
            'Gagal menyimpan perangkat daerah. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pilihan = context.watch<PilihanProvider>();
    final data = pilihan.data;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title:
            Text(_ubah ? 'Ubah perangkat daerah' : 'Tambah perangkat daerah'),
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
                    Container(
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
                              _error!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SectionCard(
                    title: 'Identitas instansi',
                    icon: Icons.apartment_rounded,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _namaCtrl,
                          enabled: !_saving,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Nama perangkat daerah *',
                            errorText: _err('nama'),
                          ),
                          onChanged: (_) => _bersihkan('nama'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Nama wajib diisi.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _kodeCtrl,
                          enabled: !_saving,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Kode *',
                            hintText: 'Contoh: DISKOMINFO, KEC-ABUNG',
                            errorText: _err('kode'),
                          ),
                          onChanged: (_) => _bersihkan('kode'),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Kode wajib diisi.'
                              : null,
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _jenis,
                          decoration: InputDecoration(
                            labelText: 'Jenis *',
                            errorText: _err('jenis'),
                          ),
                          items: [
                            for (final opsi in data.jenisPerangkatDaerah)
                              DropdownMenuItem(
                                value: opsi.value,
                                child: Text(opsi.label),
                              ),
                          ],
                          onChanged: _saving
                              ? null
                              : (value) {
                                  setState(() => _jenis = value);
                                  _bersihkan('jenis');
                                },
                          validator: (v) =>
                              v == null ? 'Jenis wajib dipilih.' : null,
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
                label: Text(
                  _saving ? 'Menyimpan...' : 'Simpan perangkat daerah',
                ),
              ),
            ),
    );
  }
}
