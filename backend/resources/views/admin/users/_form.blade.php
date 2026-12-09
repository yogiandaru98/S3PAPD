@php
    /** @var \App\Models\User $user */
@endphp

<div class="row g-3">
    <div class="col-12 col-md-6">
        <label for="nama" class="form-label">Nama Lengkap</label>
        <input id="nama" name="nama" type="text" class="form-control @error('nama') is-invalid @enderror"
               value="{{ old('nama', $user->nama) }}" required>
        @error('nama')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-6">
        <label for="username" class="form-label">Username</label>
        <input id="username" name="username" type="text" class="form-control @error('username') is-invalid @enderror"
               value="{{ old('username', $user->username) }}" required>
        @error('username')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-6">
        <label for="email" class="form-label">Email</label>
        <input id="email" name="email" type="email" class="form-control @error('email') is-invalid @enderror"
               value="{{ old('email', $user->email) }}" required>
        @error('email')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-6">
        <label for="password" class="form-label">Password {{ $user->exists ? '(kosongkan bila tidak diubah)' : '' }}</label>
        <input id="password" name="password" type="password" class="form-control @error('password') is-invalid @enderror"
               {{ $user->exists ? '' : 'required' }} autocomplete="new-password">
        @error('password')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-6">
        <label for="peran" class="form-label">Peran</label>
        <select id="peran" name="peran" class="form-select @error('peran') is-invalid @enderror" required>
            <option value="">Pilih peran</option>
            @foreach($peran as $value => $label)
                <option value="{{ $value }}" @selected(old('peran', $user->peran?->value) === $value)>{{ $label }}</option>
            @endforeach
        </select>
        @error('peran')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
    <div class="col-12 col-md-6">
        <label for="perangkat_daerah_id" class="form-label">Perangkat Daerah</label>
        <select id="perangkat_daerah_id" name="perangkat_daerah_id" class="form-select @error('perangkat_daerah_id') is-invalid @enderror">
            <option value="">- Tidak terhubung -</option>
            @foreach($perangkatDaerah as $opd)
                <option value="{{ $opd->id }}" @selected((string) old('perangkat_daerah_id', $user->perangkat_daerah_id) === (string) $opd->id)>{{ $opd->nama }}</option>
            @endforeach
        </select>
        <div class="form-text">Wajib untuk peran Operator.</div>
        @error('perangkat_daerah_id')<div class="invalid-feedback">{{ $message }}</div>@enderror
    </div>
</div>
