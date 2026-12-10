import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/providers_ringkasan.dart';

/// Nilai filter lanjutan daftar permintaan.
class FilterValue {
  const FilterValue({
    this.prioritas = '',
    this.opd = '',
    this.developer = '',
  });

  final String prioritas;
  final String opd;
  final String developer;
}

/// Bottom sheet filter prioritas/OPD/developer.
class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.awal,
    required this.admin,
  });

  final FilterValue awal;
  final bool admin;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String _prioritas = widget.awal.prioritas;
  late String _opd = widget.awal.opd;
  late String _developer = widget.awal.developer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PilihanProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pilihan = context.watch<PilihanProvider>();
    final theme = Theme.of(context);
    final data = pilihan.data;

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
            Text('Filter permintaan', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Persempit daftar tanpa mengubah kata pencarian.',
              style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 18),
            if (data == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: pilihan.error == null
                      ? const CircularProgressIndicator()
                      : Text(
                          pilihan.error!,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall,
                        ),
                ),
              )
            else ...[
              DropdownButtonFormField<String>(
                initialValue: _prioritas,
                decoration: const InputDecoration(labelText: 'Prioritas'),
                items: [
                  const DropdownMenuItem(
                      value: '', child: Text('Semua prioritas')),
                  for (final opsi in data.prioritas)
                    DropdownMenuItem(
                        value: opsi.value, child: Text(opsi.label)),
                ],
                onChanged: (value) => setState(() => _prioritas = value ?? ''),
              ),
              if (widget.admin) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _opd,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Perangkat daerah',
                  ),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Semua OPD')),
                    for (final opd in data.perangkatDaerah)
                      DropdownMenuItem(
                        value: '${opd.id}',
                        child: Text(
                          opd.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _opd = value ?? ''),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _developer,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Developer'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Semua developer'),
                    ),
                    for (final dev in data.developer)
                      DropdownMenuItem(
                        value: '${dev.id}',
                        child: Text(
                          '${dev.nama} · ${dev.tugasAktif} tugas',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _developer = value ?? ''),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(
                  FilterValue(
                    prioritas: _prioritas,
                    opd: _opd,
                    developer: _developer,
                  ),
                ),
                icon: const Icon(Icons.filter_alt_rounded, size: 18),
                label: const Text('Terapkan filter'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(context).pop(const FilterValue()),
                child: const Text('Hapus semua filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
