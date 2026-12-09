@props(['status'])

@php
    $case = $status instanceof \App\Enums\StatusPermintaan
        ? $status
        : \App\Enums\StatusPermintaan::from($status);

    $steps = [
        ['value' => 'diajukan', 'label' => 'Diajukan', 'hint' => 'Permintaan diterima'],
        ['value' => 'diverifikasi', 'label' => 'Diverifikasi', 'hint' => 'Kebutuhan diperiksa admin'],
        ['value' => 'disetujui', 'label' => 'Disetujui', 'hint' => 'Developer ditugaskan'],
        ['value' => 'dikerjakan', 'label' => 'Dikerjakan', 'hint' => 'Pekerjaan berjalan'],
        ['value' => 'selesai', 'label' => 'Selesai', 'hint' => 'Hasil diserahkan'],
    ];

    $urutan = array_column($steps, 'value');
    $aktif = array_search($case->value, $urutan, true);
    $ditolak = $case === \App\Enums\StatusPermintaan::Ditolak;
    $aktif = $aktif === false ? ($case === \App\Enums\StatusPermintaan::Selesai ? 4 : 0) : $aktif;
@endphp

<ol {{ $attributes->class(['workflow-rail']) }} aria-label="Alur permintaan">
    @foreach($steps as $index => $step)
        @php
            $selesai = ! $ditolak && $index < $aktif;
            $sekarang = ! $ditolak && $index === $aktif;
            $ditolakDiSini = $ditolak && $index === 1;
            $kelas = $selesai ? 'is-done' : ($sekarang ? 'is-current' : 'is-upcoming');
            if ($ditolakDiSini) {
                $kelas = 'is-rejected';
            }
        @endphp
        <li @class(['workflow-rail__step', $kelas]) @if($sekarang) aria-current="step" @endif>
            <span class="workflow-rail__marker" aria-hidden="true">
                @if($selesai)
                    <x-icon name="check" :size="12" />
                @elseif($ditolakDiSini)
                    <x-icon name="x" :size="12" />
                @else
                    <span class="workflow-rail__number">{{ $index + 1 }}</span>
                @endif
            </span>
            <span class="workflow-rail__copy">
                <span class="workflow-rail__label">
                    {{ $ditolakDiSini ? 'Ditolak' : $step['label'] }}
                </span>
                <span class="workflow-rail__hint">
                    {{ $ditolakDiSini ? 'Permintaan tidak dilanjutkan' : $step['hint'] }}
                </span>
            </span>
        </li>
        @if($ditolakDiSini)
            @break
        @endif
    @endforeach
</ol>