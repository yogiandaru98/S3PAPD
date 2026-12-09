@extends('layouts.app')

@section('title', 'Daftar permintaan')

@section('content')
    <div class="page-heading">
        <div class="page-heading__main">
            <p class="context-line">Ruang kerja<span class="dot">·</span>{{ auth()->user()->peran->label() }}</p>
            <h1 class="page-title">Daftar permintaan</h1>
            <p class="page-lede">Cari, filter, dan buka detail permintaan. Data mengikuti hak akses peran Anda.</p>
        </div>
        <div class="page-actions">
            @if(auth()->user()->isOperator())
                <a href="{{ route('permintaan.create') }}" class="btn btn-primary">
                    <x-icon name="plus" :size="16" /> Ajukan permintaan
                </a>
            @endif
        </div>
    </div>

    <div class="filter-bar" role="search" aria-label="Filter permintaan">
        <div class="filter-search">
            <x-icon name="search" :size="17" />
            <label class="visually-hidden" for="filter-q">Cari nomor atau judul</label>
            <input id="filter-q" type="search" class="form-control" placeholder="Cari nomor atau judul..."
                   value="{{ request('q') }}" autocomplete="off">
        </div>
        <div class="filter-group" id="filter-group">
            <div class="filter-field">
                <label class="form-label" for="filter-status">Status</label>
                <select id="filter-status" class="form-select">
                    <option value="">Semua status</option>
                    @foreach($statuses as $value => $label)
                        <option value="{{ $value }}" @selected(request('status') === $value)>{{ $label }}</option>
                    @endforeach
                </select>
            </div>
            <div class="filter-field">
                <label class="form-label" for="filter-prioritas">Prioritas</label>
                <select id="filter-prioritas" class="form-select">
                    <option value="">Semua prioritas</option>
                    @foreach($prioritas as $value => $label)
                        <option value="{{ $value }}" @selected(request('prioritas') === $value)>{{ $label }}</option>
                    @endforeach
                </select>
            </div>
            @if(auth()->user()->isAdmin())
                <div class="filter-field filter-field--wide">
                    <label class="form-label" for="filter-opd">Perangkat daerah</label>
                    <select id="filter-opd" class="form-select">
                        <option value="">Semua OPD</option>
                        @foreach($perangkatDaerah as $opd)
                            <option value="{{ $opd->id }}" @selected((string) request('perangkat_daerah_id') === (string) $opd->id)>{{ $opd->nama }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="filter-field filter-field--wide">
                    <label class="form-label" for="filter-developer">Developer</label>
                    <select id="filter-developer" class="form-select">
                        <option value="">Semua developer</option>
                        @foreach($developers as $developer)
                            <option value="{{ $developer->id }}" @selected((string) request('developer_id') === (string) $developer->id)>{{ $developer->nama }}</option>
                        @endforeach
                    </select>
                </div>
            @endif
            <div class="filter-field filter-field--action">
                <button id="tombol-muat" type="button" class="btn btn-outline-secondary">
                    <x-icon name="refresh" :size="15" /> Muat ulang
                </button>
            </div>
        </div>
        <button type="button" class="filter-toggle" data-filter-toggle aria-expanded="false" aria-controls="filter-group">
            <x-icon name="filter" :size="15" /> <span>Filter</span>
        </button>
    </div>

    <div class="filter-summary" aria-live="polite" id="ringkasan-filter">Memuat data...</div>

    <div class="panel list-page" style="margin-top:12px;">
        <div class="panel__body panel__body--flush">
            <div class="table-responsive">
                <table id="tabel-permintaan" class="data-table w-100">
                    <caption class="visually-hidden">Daftar permintaan aplikasi perangkat daerah</caption>
                    <thead>
                        <tr>
                            <th scope="col" class="cell-hide-mobile cell-hide-tablet">Nomor</th>
                            <th scope="col">Permintaan</th>
                            <th scope="col" class="cell-hide-mobile cell-hide-tablet">Jenis</th>
                            <th scope="col" class="cell-hide-mobile">Perangkat daerah</th>
                            <th scope="col" class="cell-hide-mobile cell-hide-tablet">Prioritas</th>
                            <th scope="col">Status</th>
                            <th scope="col" class="cell-hide-mobile cell-hide-tablet">Target</th>
                            <th scope="col" style="text-align:right;">Aksi</th>
                        </tr>
                    </thead>
                </table>
            </div>
        </div>
    </div>
@endsection

@push('scripts')
<script>
    const urlData = "{{ route('permintaan.data') }}";
    const esc = (value) => $('<div>').text(value ?? '').html();

    function nilai(id) {
        const elemen = document.getElementById(id);
        return elemen ? elemen.value : '';
    }

    function parameterFilter() {
        return {
            status: nilai('filter-status'),
            prioritas: nilai('filter-prioritas'),
            perangkat_daerah_id: nilai('filter-opd'),
            developer_id: nilai('filter-developer'),
            q: nilai('filter-q'),
        };
    }

    const tabel = $('#tabel-permintaan').DataTable({
        ajax: {
            url: urlData,
            dataSrc: 'data',
            data: function (d) {
                Object.assign(d, parameterFilter());
            },
        },
        responsive: false,
        autoWidth: false,
        processing: true,
        searching: false,
        dom: 'rt<"dt-footer"ilp>',
        columns: [
            {
                data: 'nomor',
                className: 'cell-hide-mobile cell-hide-tablet',
                render: (data, type, row) => `<a href="${esc(row.url)}" class="data-table__num">${esc(data)}</a>`,
            },
            {
                data: 'judul',
                className: 'cell-title',
                render: (data, type, row) => `
                    <div class="data-table__title">
                        <a href="${esc(row.url)}">${esc(data)}</a>
                        <span class="data-table__meta">${esc(row.nomor)} · ${esc(row.jenis)} · ${esc(row.perangkat_daerah || '-')}</span>
                    </div>`,
            },
            { data: 'jenis', className: 'cell-hide-mobile cell-hide-tablet' },
            {
                data: 'perangkat_daerah',
                className: 'cell-hide-mobile',
                render: (data) => data ? esc(data) : '<span class="muted">-</span>',
            },
            {
                data: 'prioritas',
                className: 'cell-hide-mobile cell-hide-tablet',
                render: (data, type, row) => data
                    ? `<span class="priority-badge priority-badge--${esc((row.prioritas || '').toLowerCase())}">${esc(data)}</span>`
                    : '<span class="muted">-</span>',
            },
            {
                data: 'status_label',
                className: 'cell-status',
                render: (data, type, row) => `<span class="status-badge status-badge--${esc(row.status)}"><span class="status-badge__dot" aria-hidden="true"></span>${esc(data)}</span>`,
            },
            {
                data: 'target_tanggal',
                className: 'cell-hide-mobile cell-hide-tablet',
                render: (data, type, row) => `<span class="num">${esc(data || '-')}</span>${row.terlambat ? ' <span class="status-badge status-badge--ditolak">Terlambat</span>' : ''}`,
            },
            {
                data: 'id',
                orderable: false,
                searchable: false,
                className: 'cell-actions data-table__actions',
                render: (data, type, row) => `<a class="btn btn-outline-primary btn-sm" href="${esc(row.url)}">Detail <span aria-hidden="true">→</span></a>`,
            },
        ],
        order: [[0, 'desc']],
        pageLength: 10,
        language: {
            lengthMenu: 'Tampilkan _MENU_ data',
            info: 'Menampilkan _START_ sampai _END_ dari _TOTAL_ data',
            infoEmpty: 'Tidak ada data',
            zeroRecords: 'Tidak ada permintaan yang cocok',
            emptyTable: 'Belum ada permintaan.',
            processing: 'Memuat data...',
            loadingRecords: 'Memuat data...',
            paginate: { first: 'Pertama', last: 'Terakhir', next: 'Berikutnya', previous: 'Sebelumnya' },
        },
    });

    function perbaruiRingkasan(total) {
        const ringkasan = document.getElementById('ringkasan-filter');
        ringkasan.textContent = `${total} permintaan cocok dengan filter.`;
    }

    tabel.on('xhr.dt', function (event, settings, json) {
        if (json && typeof json.recordsFiltered !== 'undefined') {
            perbaruiRingkasan(json.recordsFiltered);
        }
    });

    let timerCari;
    document.getElementById('filter-q').addEventListener('input', function () {
        clearTimeout(timerCari);
        timerCari = setTimeout(function () { tabel.ajax.reload(); }, 350);
    });

    for (const id of ['filter-status', 'filter-prioritas', 'filter-opd', 'filter-developer']) {
        const elemen = document.getElementById(id);
        if (elemen) elemen.addEventListener('change', function () { tabel.ajax.reload(); });
    }

    document.getElementById('tombol-muat').addEventListener('click', function () {
        tabel.ajax.reload();
    });

    // Filter sekunder dilipat di layar sempit agar daftar langsung terlihat.
    const barFilter = document.querySelector('.filter-bar');
    const tombolFilter = document.querySelector('[data-filter-toggle]');
    const grupFilter = document.getElementById('filter-group');

    function aturFilter(terbuka) {
        if (!barFilter || !tombolFilter || !grupFilter) return;
        barFilter.classList.toggle('is-collapsed', !terbuka);
        tombolFilter.setAttribute('aria-expanded', terbuka ? 'true' : 'false');
        tombolFilter.querySelector('span').textContent = terbuka ? 'Sembunyikan' : 'Filter';
    }

    if (tombolFilter) {
        tombolFilter.addEventListener('click', function () {
            aturFilter(barFilter.classList.contains('is-collapsed'));
        });
        aturFilter(window.matchMedia('(min-width: 768px)').matches);
    }
</script>
@endpush