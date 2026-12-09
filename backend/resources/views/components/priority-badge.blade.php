@props(['prioritas' => null])

@if($prioritas)
    @php
        $case = $prioritas instanceof \App\Enums\Prioritas
            ? $prioritas
            : \App\Enums\Prioritas::from($prioritas);
    @endphp
    <span {{ $attributes->class(['priority-badge', 'priority-badge--'.$case->value]) }}>
        {{ $case->label() }}
    </span>
@endif