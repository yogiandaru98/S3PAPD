@php
    /** @var \App\Models\User $user */
@endphp

<div class="form-section">
    <h2 class="form-section__title">Identitas pengguna</h2>
    <p class="form-section__hint">Nama akan tampil pada riwayat status dan catatan pekerjaan.</p>

    <div class="form-grid">
        <div>
            <label for="nama" class="form-label">Nama lengkap <span class="text-danger">*</span></label>
            <input id="nama" name="nama" type="text" class="form-control @error('nama') is-invalid @enderror"
                   value="{{ old('nama', $user->nama) }}" required aria-describedby="nama-error">
            @error('nama')<div class="field-error" id="nama-error">{{ $message }}</div>@enderror
        </div>
        <div>
            <label for="username" class="form-label">Username <span class="text-danger">*</span></label>
            <input id="username" name="username" type="text" class="form-control @error('username') is-invalid @enderror"
                   value="{{ old('username', $user->username) }}" required autocomplete="username" aria-describedby="username-error">
            @error('username')<div class="field-error" id="username-error">{{ $message }}</div>@enderror
        </div>
        <div>
            <label for="email" class="form-label">Email <span class="text-danger">*</span></label>
            <input id="email" name="email" type="email" class="form-control @error('email') is-invalid @enderror"
                   value="{{ old('email', $user->email) }}" required autocomplete="email" aria-describedby="email-error">
            @error('email')<div class="field-error" id="email-error">{{ $message }}</div>@enderror
        </div>
        <div>
            <label for="password" class="form-label">Password {{ $user->exists ? '(kosongkan bila tidak diubah)' : '' }}</label>
            <input id="password" name="password" type="password" class="form-control @error('password') is-invalid @enderror"
                   {{ $user->exists ? '' : 'required' }} autocomplete="new-password" aria-describedby="password-error password-help">
            @error('password')<div class="field-error" id="password-error">{{ $message }}</div>@enderror
            <p class="form-text" id="password-help">Minimal 8 karakter. Gunakan kombinasi yang tidak dipakai di layanan lain.</p>
        </div>
    </div>
</div>

<div class="form-section">
    <h2 class="form-section__title">Peran dan penempatan</h2>
    <p class="form-section__hint">Peran menentukan akses data dan tindakan yang tersedia.</p>

    <div class="form-grid">
        <div>
            <label for="peran" class="form-label">Peran <span class="text-danger">*</span></label>
            <select id="peran" name="peran" class="form-select @error('peran') is-invalid @enderror" required aria-describedby="peran-help peran-error">
                <option value="">Pilih peran</option>
                @foreach($peran as $value => $label)
                    <option value="{{ $value }}" @selected(old('peran', $user->peran?->value) === $value)>{{ $label }}</option>
                @endforeach
            </select>
            @error('peran')<div class="field-error" id="peran-error">{{ $message }}</div>@enderror
            <p class="form-text" id="peran-help">Operator wajib terhubung ke perangkat daerah.</p>
        </div>
        <div>
            <label for="perangkat_daerah_id" class="form-label">Perangkat daerah</label>
            <select id="perangkat_daerah_id" name="perangkat_daerah_id" class="form-select @error('perangkat_daerah_id') is-invalid @enderror" aria-describedby="opd-error">
                <option value="">Tidak terhubung</option>
                @foreach($perangkatDaerah as $opd)
                    <option value="{{ $opd->id }}" @selected((string) old('perangkat_daerah_id', $user->perangkat_daerah_id) === (string) $opd->id)>{{ $opd->nama }}</option>
                @endforeach
            </select>
            @error('perangkat_daerah_id')<div class="field-error" id="opd-error">{{ $message }}</div>@enderror
        </div>
    </div>
</div>