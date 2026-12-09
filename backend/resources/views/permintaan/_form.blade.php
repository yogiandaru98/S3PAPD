@php
    /** @var \App\Models\Permintaan|null $permintaan */
    $permintaan = $permintaan ?? null;
@endphp

<div class="form-section">
    <h2 class="form-section__title">Detail permintaan</h2>
    <p class="form-section__hint">Tuliskan kebutuhan secara spesifik agar admin dan developer dapat menilainya.</p>

    <div class="form-grid">
        <div class="span-2">
            <label for="judul" class="form-label">Judul permintaan <span class="text-danger">*</span></label>
            <input id="judul" name="judul" type="text" maxlength="150"
                   class="form-control @error('judul') is-invalid @enderror"
                   value="{{ old('judul', $permintaan?->judul) }}"
                   placeholder="Contoh: Integrasi peta layanan kecamatan"
                   required aria-describedby="judul-error judul-count">
            @error('judul')<div class="field-error" id="judul-error">{{ $message }}</div>@enderror
            <span class="char-count" id="judul-count" data-counter-output></span>
        </div>

        <div>
            <label for="jenis" class="form-label">Jenis <span class="text-danger">*</span></label>
            <select id="jenis" name="jenis" class="form-select @error('jenis') is-invalid @enderror" required aria-describedby="jenis-error">
                <option value="">Pilih jenis</option>
                @foreach($jenis as $value => $label)
                    <option value="{{ $value }}" @selected(old('jenis', $permintaan?->jenis?->value) === $value)>{{ $label }}</option>
                @endforeach
            </select>
            @error('jenis')<div class="field-error" id="jenis-error">{{ $message }}</div>@enderror
        </div>

        <div>
            <label for="target_tanggal" class="form-label">Target tanggal <span class="text-danger">*</span></label>
            <input id="target_tanggal" name="target_tanggal" type="date"
                   class="form-control @error('target_tanggal') is-invalid @enderror"
                   value="{{ old('target_tanggal', $permintaan?->target_tanggal?->format('Y-m-d')) }}"
                   required aria-describedby="target-error">
            @error('target_tanggal')<div class="field-error" id="target-error">{{ $message }}</div>@enderror
            <p class="form-text">Tanggal ini menjadi acuan pemantauan keterlambatan.</p>
        </div>

        <div class="span-2">
            <label for="deskripsi" class="form-label">Deskripsi kebutuhan <span class="text-danger">*</span></label>
            <textarea id="deskripsi" name="deskripsi" rows="7" maxlength="5000"
                      class="form-control @error('deskripsi') is-invalid @enderror"
                      placeholder="Jelaskan masalah, pengguna yang terdampak, dan hasil yang diharapkan..."
                      required aria-describedby="deskripsi-error">{{ old('deskripsi', $permintaan?->deskripsi) }}</textarea>
            @error('deskripsi')<div class="field-error" id="deskripsi-error">{{ $message }}</div>@enderror
            <span class="char-count" id="deskripsi-count" data-counter-output></span>
        </div>
    </div>
</div>

<div class="form-section">
    <h2 class="form-section__title">Lampiran pendukung</h2>
    <p class="form-section__hint">Opsional. Lampiran membantu admin memahami konteks tanpa perlu bertanya ulang.</p>

    @if($permintaan?->lampiran->isNotEmpty())
        <div class="mb-3">
            @foreach($permintaan->lampiran as $file)
                <div class="attachment-row">
                    <span class="attachment-row__icon"><x-icon name="paperclip" :size="16" /></span>
                    <div class="attachment-row__copy">
                        <div class="attachment-row__name">{{ $file->nama_file }}</div>
                        <div class="attachment-row__meta">{{ $file->ukuranTerbaca() }}</div>
                    </div>
                    <a href="{{ route('lampiran.unduh', $file) }}" class="btn btn-outline-primary btn-sm">Unduh</a>
                </div>
            @endforeach
        </div>
    @endif

    <label for="lampiran" class="form-label">Tambah file <span class="muted">(opsional)</span></label>
    <input id="lampiran" name="lampiran" type="file" accept=".pdf,.jpg,.jpeg,.png"
           class="form-control @error('lampiran') is-invalid @enderror" aria-describedby="lampiran-help lampiran-error">
    <p class="form-text" id="lampiran-help">PDF, JPG, atau PNG. Maksimal 2 MB. File baru akan ditambahkan, bukan menggantikan file lama.</p>
    @error('lampiran')<div class="field-error" id="lampiran-error">{{ $message }}</div>@enderror
</div>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        [['judul', 'judul-count'], ['deskripsi', 'deskripsi-count']].forEach(function ([fieldId, outputId]) {
            var field = document.getElementById(fieldId);
            var output = document.getElementById(outputId);
            if (!field || !output) return;
            var maks = field.getAttribute('maxlength');
            var perbarui = function () {
                output.textContent = field.value.length + ' / ' + maks + ' karakter';
            };
            field.addEventListener('input', perbarui);
            perbarui();
        });
    });
</script>