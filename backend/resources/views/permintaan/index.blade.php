@extends('layouts.app')

@section('title', 'Daftar Permintaan')

@section('content')
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h1 class="h4 mb-0">Daftar Permintaan</h1>
            <p class="text-muted small mb-0">Data yang tampil mengikuti hak akses peran Anda.</p>
        </div>
        @if(auth()->user()->isOperator())
            <a href="{{ route('permintaan.create') }}" class="btn btn-primary btn-sm">+ Ajukan Permintaan</a>
        @endif
    </div>

    <div class="card mb-3">
        <div class="card-body">
            <div class="row g-2 align-items-end">
                <div class="col-12 col-md-2">
                    <label class="form-label small mb-1" for="filter-status">Status</label>
                    <select id="filter-status" class="form-select form-select-sm">
                        <option value="">Semua status</option>
                        @foreach($statuses as $value => $label)
                            <option value="{{ $value }}">{{ $label }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-12 col-md-2">
                    <label class="form-label small mb-1" for="filter-prioritas">Prioritas</label>
                    <select id="filter-prioritas" class="form-select form-select-sm">
                        <option value="">Semua prioritas</option>
                        @foreach($prioritas as $value => $label)
                            <option value="{{ $value }}">{{ $label }}</option>
                        @endforeach
                    </select>
                </div>
                @if(auth()->user()->isAdmin())
                    <div class="col-12 col-md-2">
                        <label class="form-label small mb-1" for="filter-opd">Perangkat Daerah</label>
                        <select id="filter-opd" class="form-select form-select-sm">
                            <option value="">Semua OPD</option>
                            @foreach($perangkatDaerah as $opd)
                                <option value="{{ $opd->id }}">{{ $opd->nama }}</option>
                            @endforeach
                        </select>
                    </div>
                    <div class="col-12 col-md-2">
                        <label class="form-label small mb-1" for="filter-developer">Developer</label>
                        <select id="filter-developer" class="form-select form-select-sm">
                            <option value="">Semua developer</option>
                            @foreach($developers as $developer)
                                <option value="{{ $developer->id }}">{{ $developer->nama }}</option>
                            @endforeach
                        </select>
                    </div>
                @endif
                <div class="col-12 col-md-2">
                    <label class="form-label small mb-1" for="filter-q">Cari nomor/judul</label>
                    <input id="filter-q" type="search" class="form-control form-control-sm" placeholder="Ketik untuk mencari...">
                </div>
                <div class="col-12 col-md-2">
                    <button id="tombol-muat" type="button" class="btn btn-outline-primary btn-sm w-100">Muat ulang</button>
                </div>
            </div>
            <div id="ringkasan-filter" class="small text-muted mt-2">Memuat data...</div>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <div class="table-responsive">
                <table id="tabel-permintaan" class="table table-striped table-hover align-middle w-100">
                    <thead>
                        <tr>
                            <th class="d-none d-md-table-cell">Nomor</th>
                            <th>Judul</th>
                            <th class="d-none d-md-table-cell">Jenis</th>
                            <th class="d-none d-md-table-cell">Perangkat Daerah</th>
                            <th class="d-none d-md-table-cell">Prioritas</th>
                            <th>Status</th>
                            <th class="d-none d-md-table-cell">Target</th>
                            <th>Aksi</th>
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
        columns: [
            { data: 'nomor', className: 'd-none d-md-table-cell', render: (data, type, row) => `<a href="${esc(row.url)}" class="text-nowrap">${esc(data)}</a>` },
            { data: 'judul', render: (data) => esc(data) },
            { data: 'jenis', className: 'd-none d-md-table-cell', render: (data) => esc(data) },
            { data: 'perangkat_daerah', className: 'd-none d-md-table-cell', render: (data) => data ? esc(data) : '-' },
            {
                data: 'prioritas',
                className: 'd-none d-md-table-cell',
                render: (data, type, row) => data
                    ? `<span class="badge text-bg-${esc(row.prioritas_warna)}">${esc(data)}</span>`
                    : '<span class="text-muted">-</span>',
            },
            {
                data: 'status_label',
                render: (data, type, row) => `<span class="badge text-bg-${esc(row.status_warna)}">${esc(data)}</span>`,
            },
            {
                data: 'target_tanggal',
                className: 'd-none d-md-table-cell',
                render: (data, type, row) => `${esc(data)}${row.terlambat ? ' <span class="badge text-bg-danger">Terlambat</span>' : ''}`,
            },
            { data: 'id', orderable: false, searchable: false, render: (data, type, row) => `<a class="btn btn-outline-primary btn-sm" href="${esc(row.url)}">Detail</a>` },
        ],
        order: [[0, 'desc']],
        pageLength: 10,
        language: {
            search: 'Cari:',
            lengthMenu: 'Tampilkan _MENU_ data',
            info: 'Menampilkan _START_ sampai _END_ dari _TOTAL_ data',
            infoEmpty: 'Tidak ada data',
            zeroRecords: 'Tidak ada permintaan yang cocok',
            emptyTable: 'Tidak ada permintaan.',
            processing: 'Memuat data...',
            loadingRecords: 'Memuat data...',
            paginate: { first: 'Pertama', last: 'Terakhir', next: 'Berikutnya', previous: 'Sebelumnya' },
        },
    });

    async function perbaruiRingkasan() {
        const params = new URLSearchParams(parameterFilter());
        const ringkasan = document.getElementById('ringkasan-filter');
        ringkasan.textContent = 'Memuat data...';

        try {
            const respons = await fetch(`${urlData}?${params.toString()}`, {
                credentials: 'same-origin',
                headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' },
            });

            if (!respons.ok) {
                throw new Error('Gagal memuat data.');
            }

            const hasil = await respons.json();
            ringkasan.textContent = `${hasil.data.length} permintaan cocok dengan filter.`;
        } catch (error) {
            ringkasan.textContent = 'Gagal memuat ringkasan. Periksa koneksi Anda.';
        }
    }

    function muatUlang() {
        tabel.ajax.reload();
        perbaruiRingkasan();
    }

    let timerCari;
    document.getElementById('filter-q').addEventListener('input', function () {
        clearTimeout(timerCari);
        timerCari = setTimeout(muatUlang, 350);
    });
    document.getElementById('filter-status').addEventListener('change', muatUlang);
    document.getElementById('filter-prioritas').addEventListener('change', muatUlang);
    for (const id of ['filter-opd', 'filter-developer']) {
        const elemen = document.getElementById(id);
        if (elemen) elemen.addEventListener('change', muatUlang);
    }
    document.getElementById('tombol-muat').addEventListener('click', muatUlang);
    document.getElementById('tabel-permintaan').addEventListener('draw.dt', perbaruiRingkasan);
    perbaruiRingkasan();
</script>
@endpush
