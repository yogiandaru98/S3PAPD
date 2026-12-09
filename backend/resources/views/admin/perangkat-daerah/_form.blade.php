@php
    /** @var \App\Models\PerangkatDaerah $perangkatDaerah */
@endphp

<div class="row g-3">
    <div class="col-12 col-md-6">
        <label for="nama" class="form-label">Nama Perangkat Daerah</label>
        <input id="nama" name="nama" type="text" class="form-control @error('nama') is-invalid @enderror"
               value="{{ old('nama', $perangkatDaerah->nama) }}" required>
        @error('nama')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-3">
        <label for="kode" class="form-label">Kode</label>
        <input id="kode" name="kode" type="text" class="form-control @error('kode') is-invalid @enderror"
               value="{{ old('kode', $perangkatDaerah->kode) }}" required>
        @error('kode')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-3">
        <label for="jenis" class="form-label">Jenis</label>
        <select id="jenis" name="jenis" class="form-select @error('jenis') is-invalid @enderror" required>
            <option value="">Pilih jenis</option>
            @foreach($jenis as $value => $label)
                <option value="{{ $value }}" @selected(old('jenis', $perangkatDaerah->jenis?->value) === $value)>{{ $label }}</option>
            @endforeach
        </select>
        @error('jenis')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
</div>
