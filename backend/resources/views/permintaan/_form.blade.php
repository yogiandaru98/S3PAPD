@php
    /** @var \App\Models\Permintaan|null $permintaan */
    $permintaan = $permintaan ?? null;
@endphp

<div class="row g-3">
    <div class="col-12 col-md-8">
        <label for="judul" class="form-label">Judul Permintaan</label>
        <input id="judul" name="judul" type="text" maxlength="150"
               class="form-control @error('judul') is-invalid @enderror"
               value="{{ old('judul', $permintaan?->judul) }}" required>
        @error('judul')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-4">
        <label for="jenis" class="form-label">Jenis</label>
        <select id="jenis" name="jenis" class="form-select @error('jenis') is-invalid @enderror" required>
            <option value="">Pilih jenis</option>
            @foreach($jenis as $value => $label)
                <option value="{{ $value }}" @selected(old('jenis', $permintaan?->jenis?->value) === $value)>{{ $label }}</option>
            @endforeach
        </select>
        @error('jenis')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-4">
        <label for="target_tanggal" class="form-label">Target Tanggal</label>
        <input id="target_tanggal" name="target_tanggal" type="date"
               class="form-control @error('target_tanggal') is-invalid @enderror"
               value="{{ old('target_tanggal', $permintaan?->target_tanggal?->format('Y-m-d')) }}" required>
        @error('target_tanggal')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-8">
        <label for="lampiran" class="form-label">Lampiran Pendukung <span class="text-muted small">(opsional)</span></label>
        <input id="lampiran" name="lampiran" type="file" accept=".pdf,.jpg,.jpeg,.png"
               class="form-control @error('lampiran') is-invalid @enderror">
        <div class="form-text">Hanya PDF, JPG, atau PNG. Maksimal 2 MB.</div>
        @error('lampiran')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12">
        <label for="deskripsi" class="form-label">Deskripsi Kebutuhan</label>
        <textarea id="deskripsi" name="deskripsi" rows="6" maxlength="5000"
                  class="form-control @error('deskripsi') is-invalid @enderror" required>{{ old('deskripsi', $permintaan?->deskripsi) }}</textarea>
        @error('deskripsi')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
</div>
