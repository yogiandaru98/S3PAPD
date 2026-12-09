@php
    /** @var \App\Models\PerangkatDaerah $perangkatDaerah */
@endphp

<div class="form-section">
    <h2 class="form-section__title">Identitas instansi</h2>
    <p class="form-section__hint">Kode dipakai sebagai penanda singkat pada data dan laporan.</p>

    <div class="form-grid">
        <div class="span-2">
            <label for="nama" class="form-label">Nama perangkat daerah <span class="text-danger">*</span></label>
            <input id="nama" name="nama" type="text" class="form-control @error('nama') is-invalid @enderror"
                   value="{{ old('nama', $perangkatDaerah->nama) }}" required aria-describedby="nama-error">
            @error('nama')<div class="field-error" id="nama-error">{{ $message }}</div>@enderror
        </div>
        <div>
            <label for="kode" class="form-label">Kode <span class="text-danger">*</span></label>
            <input id="kode" name="kode" type="text" class="form-control @error('kode') is-invalid @enderror"
                   value="{{ old('kode', $perangkatDaerah->kode) }}" required aria-describedby="kode-error">
            @error('kode')<div class="field-error" id="kode-error">{{ $message }}</div>@enderror
            <p class="form-text">Contoh: DISKOMINFO, KEC-ABUNG.</p>
        </div>
        <div>
            <label for="jenis" class="form-label">Jenis <span class="text-danger">*</span></label>
            <select id="jenis" name="jenis" class="form-select @error('jenis') is-invalid @enderror" required aria-describedby="jenis-error">
                <option value="">Pilih jenis</option>
                @foreach($jenis as $value => $label)
                    <option value="{{ $value }}" @selected(old('jenis', $perangkatDaerah->jenis?->value) === $value)>{{ $label }}</option>
                @endforeach
            </select>
            @error('jenis')<div class="field-error" id="jenis-error">{{ $message }}</div>@enderror
        </div>
    </div>
</div>