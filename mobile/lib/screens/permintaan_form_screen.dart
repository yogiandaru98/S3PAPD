import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/providers.dart';
import '../providers/providers_ringkasan.dart';
import '../services/services.dart';
import '../widgets/format.dart';
import '../widgets/widgets.dart';

/// Formulir ajukan/ubah permintaan dengan lampiran PDF atau gambar.
class PermintaanFormScreen extends StatefulWidget {
  const PermintaanFormScreen({super.key, this.initial});

  /// Null berarti membuat permintaan baru.
  final PermintaanDetail? initial;

  @override
  State<PermintaanFormScreen> createState() => _PermintaanFormScreenState();
}

class _PermintaanFormScreenState extends State<PermintaanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulCtrl = TextEditingController();
  final _deskripsiCtrl = TextEditingController();

  String? _jenis;
  DateTime? _target;
  PlatformFile? _file;
  bool _saving = false;
  bool _mengunduh = false;
  String? _error;
  Map<String, String> _fieldErrors = {};

  bool get _ubah => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.initial;
    if (awal != null) {
      _judulCtrl.text = awal.permintaan.judul;
      _deskripsiCtrl.text = awal.deskripsi ?? '';
      _jenis = awal.permintaan.jenis;
      _target = DateTime.tryParse(awal.permintaan.targetTanggal ?? '');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PilihanProvider>().load();
    });
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _deskripsiCtrl.dispose();
    super.dispose();
  }

  String? _fieldError(String field) => _fieldErrors[field];

  void _bersihkanFieldError(String field) {
    if (_fieldErrors.containsKey(field)) {
      setState(() {
        _fieldErrors = Map.of(_fieldErrors)..remove(field);
      });
    }
  }

  Future<void> _pilihFile() async {
    final hasil = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      withData: false,
    );
    if (hasil == null || hasil.files.isEmpty) return;
    final file = hasil.files.single;
    if (file.path == null) {
      _pesan('Berkas tidak dapat dibaca. Coba pilih ulang.');
      return;
    }
    if (file.size > 2 * 1024 * 1024) {
      _pesan('Ukuran berkas maksimal 2 MB.');
      return;
    }
    setState(() {
      _file = file;
      _fieldErrors = Map.of(_fieldErrors)..remove('lampiran');
    });
  }

  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final awal = _target ?? sekarang.add(const Duration(days: 7));
    final hasil = await showDatePicker(
      context: context,
      initialDate: awal.isBefore(sekarang) ? sekarang : awal,
      firstDate: DateTime(2000),
      lastDate: DateTime(sekarang.year + 5),
      helpText: 'Pilih target tanggal',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (hasil == null) return;
    setState(() {
      _target = hasil;
      _fieldErrors = Map.of(_fieldErrors)..remove('target_tanggal');
    });
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    if (_target == null) {
      setState(() {
        _fieldErrors = {
          ..._fieldErrors,
          'target_tanggal': 'Target tanggal wajib diisi.'
        };
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = {};
    });

    final api = context.read<ApiService>();
    final auth = context.read<AuthProvider>();
    try {
      PermintaanDetail hasil;
      if (_ubah) {
        final awal = widget.initial!;
        hasil = await api.ubahPermintaan(
          awal.permintaan.id,
          judul: _judulCtrl.text,
          jenis: _jenis!,
          deskripsi: _deskripsiCtrl.text,
          targetTanggal: _target!,
        );
        if (_file != null) {
          hasil = await api.unggahLampiran(
            awal.permintaan.id,
            _file!.path!,
            nama: _file!.name,
          );
        }
      } else {
        hasil = await api.buatPermintaan(
          judul: _judulCtrl.text,
          jenis: _jenis!,
          deskripsi: _deskripsiCtrl.text,
          targetTanggal: _target!,
          lampiranPath: _file?.path,
          lampiranNama: _file?.name,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(hasil);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.unauthorized) {
        await auth.forceSessionExpired();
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
        _error = 'Gagal menyimpan permintaan. Periksa koneksi lalu coba lagi.';
      });
    }
  }

  Future<void> _unduh(Lampiran file) async {
    if (_mengunduh) return;
    setState(() => _mengunduh = true);
    try {
      final bytes = await context.read<ApiService>().unduhLampiran(file.id);
      final dir = await getTemporaryDirectory();
      final aman = file.namaFile.replaceAll(RegExp(r'[^\w\.\-]'), '_');
      final tujuan = File('${dir.path}/$aman');
      await tujuan.writeAsBytes(bytes, flush: true);
      final hasil = await OpenFilex.open(tujuan.path);
      if (hasil.type != ResultType.done) {
        _pesan(hasil.message.isEmpty
            ? 'Berkas tersimpan di ${tujuan.path}'
            : hasil.message);
      }
    } on ApiException catch (e) {
      _pesan(e.message);
    } catch (_) {
      _pesan('Gagal mengunduh lampiran.');
    } finally {
      if (mounted) setState(() => _mengunduh = false);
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
    final pilihan = context.watch<PilihanProvider>();
    final theme = Theme.of(context);
    final data = pilihan.data;

    return Scaffold(
      appBar: AppBar(
        title: Text(_ubah ? 'Ubah permintaan' : 'Ajukan permintaan'),
        actions: [
          if (_ubah)
            IconButton(
              onPressed: _saving ? null : _kirim,
              tooltip: 'Simpan perubahan',
              icon: const Icon(Icons.save_outlined),
            ),
        ],
      ),
      body: pilihan.loading && data == null
          ? const Center(child: CircularProgressIndicator())
          : pilihan.error != null && data == null
              ? ErrorView(
                  message: pilihan.error!,
                  onRetry: () =>
                      context.read<PilihanProvider>().load(paksa: true),
                )
              : data == null
                  ? const EmptyView(message: 'Pilihan formulir tidak tersedia.')
                  : Form(
                      key: _formKey,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                        children: [
                          if (_ubah)
                            _InfoBanner(
                              text:
                                  '${widget.initial!.permintaan.nomor} · hanya permintaan berstatus Diajukan yang dapat diubah.',
                            ),
                          if (_error != null) ...[
                            _ErrorBanner(message: _error!),
                            const SizedBox(height: 12),
                          ],
                          SectionCard(
                            title: 'Detail permintaan',
                            icon: Icons.edit_note_rounded,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TextFormField(
                                  controller: _judulCtrl,
                                  maxLength: 150,
                                  textInputAction: TextInputAction.next,
                                  enabled: !_saving,
                                  decoration: InputDecoration(
                                    labelText: 'Judul permintaan *',
                                    hintText: 'Contoh: Integrasi peta layanan',
                                    errorText: _fieldError('judul'),
                                  ),
                                  onChanged: (_) =>
                                      _bersihkanFieldError('judul'),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Judul wajib diisi.'
                                          : null,
                                ),
                                const SizedBox(height: 4),
                                DropdownButtonFormField<String>(
                                  initialValue: _jenis,
                                  decoration: InputDecoration(
                                    labelText: 'Jenis *',
                                    errorText: _fieldError('jenis'),
                                  ),
                                  items: [
                                    for (final opsi in data.jenis)
                                      DropdownMenuItem(
                                        value: opsi.value,
                                        child: Text(opsi.label),
                                      ),
                                  ],
                                  onChanged: _saving
                                      ? null
                                      : (value) {
                                          setState(() => _jenis = value);
                                          _bersihkanFieldError('jenis');
                                        },
                                  validator: (v) => v == null
                                      ? 'Jenis permintaan wajib dipilih.'
                                      : null,
                                ),
                                const SizedBox(height: 12),
                                InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: _saving ? null : _pilihTanggal,
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: 'Target tanggal *',
                                      errorText: _fieldError('target_tanggal'),
                                      suffixIcon: const Icon(
                                        Icons.event_outlined,
                                        size: 20,
                                      ),
                                    ),
                                    child: Text(
                                      _target == null
                                          ? 'Pilih tanggal'
                                          : formatTanggal(
                                              '${_target!.year.toString().padLeft(4, '0')}-'
                                              '${_target!.month.toString().padLeft(2, '0')}-'
                                              '${_target!.day.toString().padLeft(2, '0')}',
                                            ),
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: _target == null
                                            ? theme.colorScheme.onSurfaceVariant
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _deskripsiCtrl,
                                  minLines: 6,
                                  maxLines: 12,
                                  maxLength: 5000,
                                  enabled: !_saving,
                                  decoration: InputDecoration(
                                    labelText: 'Deskripsi kebutuhan *',
                                    hintText:
                                        'Jelaskan masalah, pengguna terdampak, dan hasil yang diharapkan...',
                                    alignLabelWithHint: true,
                                    errorText: _fieldError('deskripsi'),
                                  ),
                                  onChanged: (_) =>
                                      _bersihkanFieldError('deskripsi'),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Deskripsi kebutuhan wajib diisi.'
                                          : null,
                                ),
                              ],
                            ),
                          ),
                          SectionCard(
                            title: 'Lampiran pendukung',
                            icon: Icons.attach_file_rounded,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (widget.initial?.lampiran.isNotEmpty ==
                                    true) ...[
                                  for (final file in widget.initial!.lampiran)
                                    _ExistingFile(
                                      file: file,
                                      busy: _mengunduh,
                                      onUnduh: () => _unduh(file),
                                    ),
                                  const SizedBox(height: 6),
                                ],
                                if (_file != null)
                                  _SelectedFile(
                                    file: _file!,
                                    onRemove: _saving
                                        ? null
                                        : () => setState(() => _file = null),
                                  )
                                else
                                  OutlinedButton.icon(
                                    onPressed: _saving ? null : _pilihFile,
                                    icon: const Icon(
                                      Icons.upload_file_rounded,
                                      size: 19,
                                    ),
                                    label: const Text('Pilih berkas'),
                                  ),
                                if (_fieldError('lampiran') != null) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    _fieldError('lampiran')!,
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Text(
                                  'Opsional. PDF, JPG, atau PNG maksimal 2 MB. Lampiran baru ditambahkan tanpa mengganti berkas lama.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 10,
                                    height: 1.45,
                                  ),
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
                onPressed: _saving ? null : _kirim,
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
                  _saving
                      ? 'Menyimpan...'
                      : (_ubah ? 'Simpan perubahan' : 'Simpan permintaan'),
                ),
              ),
            ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10.5,
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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

class _ExistingFile extends StatelessWidget {
  const _ExistingFile({
    required this.file,
    required this.busy,
    required this.onUnduh,
  });

  final Lampiran file;
  final bool busy;
  final VoidCallback onUnduh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.description_outlined,
              size: 19, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              file.namaFile,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
            ),
          ),
          IconButton(
            onPressed: busy ? null : onUnduh,
            tooltip: 'Unduh ${file.namaFile}',
            icon: busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.download_rounded, size: 19),
          ),
        ],
      ),
    );
  }
}

class _SelectedFile extends StatelessWidget {
  const _SelectedFile({required this.file, required this.onRemove});

  final PlatformFile file;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: .5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(Icons.insert_drive_file_outlined,
              size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
                Text(
                  '${(file.size / 1024).toStringAsFixed(0)} KB',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: 'Hapus pilihan berkas',
            icon: const Icon(Icons.close_rounded, size: 19),
          ),
        ],
      ),
    );
  }
}
