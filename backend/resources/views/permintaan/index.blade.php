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
                <div class="col-12 col-md-3">
                    <label class="form-label small mb-1" for="filter-status">Status</label>
                    <select id="filter-status" class="form-select form-select-sm">
                        <option value="">Semua status</option>
                        @foreach($statuses as $value => $label)
                            <option value="{{ $value }}">{{ $label }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-12 col-md-3">
                    <label class="form-label small mb-1" for="filter-prioritas">Prioritas</label>
                    <select id="filter-prioritas" class="form-select form-select-sm">
                        <option value="">Semua prioritas</option>
                        @foreach($prioritas as $value => $label)
                            <option value="{{ $value }}">{{ $label }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-12 col-md-4">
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
                            <th>Nomor</th>
                            <th>Judul</th>
                            <th>Jenis</th>
                            <th>Perangkat Daerah</th>
                            <th>Prioritas</th>
                            <th>Status</th>
                            <th>Target</th>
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

    function parameterFilter() {
        return {
            status: document.getElementById('filter-status').value,
            prioritas: document.getElementById('filter-prioritas').value,
            q: document.getElementById('filter-q').value,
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
        columns: [
            { data: 'nomor', render: (data, type, row) => `<a href="${row.url}" class="text-nowrap">${data}</a>` },
            { data: 'judul' },
            { data: 'jenis' },
            { data: 'perangkat_daerah', defaultContent: '-' },
            {
                data: 'prioritas',
                defaultContent: '-',
                render: (data, type, row) => data
                    ? `<span class="badge text-bg-${row.prioritas_warna}">${data}</span>`
                    : '<span class="text-muted">-</span>',
            },
            {
                data: 'status_label',
                render: (data, type, row) => `<span class="badge text-bg-${row.status_warna}">${data}</span>`,
            },
            {
                data: 'target_tanggal',
                render: (data, type, row) => `${data}${row.terlambat ? ' <span class="badge text-bg-danger">Terlambat</span>' : ''}`,
            },
            { data: 'id', orderable: false, searchable: false, render: (data, type, row) => `<a class="btn btn-outline-primary btn-sm" href="${row.url}">Detail</a>` },
        ],
        order: [[0, 'desc']],
        pageLength: 10,
        language: {
            search: 'Cari:',
            lengthMenu: 'Tampilkan _MENU_ data',
            info: 'Menampilkan _START_ sampai _END_ dari _TOTAL_ data',
            infoEmpty: 'Tidak ada data',
            zeroRecords: 'Tidak ada permintaan yang cocok',
            paginate: { first: 'Pertama', last: 'Terakhir', next: 'Berikutnya', previous: 'Sebelumnya' },
        },
    });

    async function perbaruiRingkasan() {
        const params = new URLSearchParams(parameterFilter());
        const ringkasan = document.getElementById('ringkasan-filter');
        ringkasan.textContent = 'Memuat data...';

        try {
            const respons = await fetch(`${urlData}?${params.toString()}`, {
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
    document.getElementById('tombol-muat').addEventListener('click', muatUlang);
    document.getElementById('tabel-permintaan').addEventListener('draw.dt', perbaruiRingkasan);
    perbaruiRingkasan();
</script>
@endpush
