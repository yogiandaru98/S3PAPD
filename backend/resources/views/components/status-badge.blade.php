@props(['status'])

@php
    $case = $status instanceof \App\Enums\StatusPermintaan
        ? $status
        : \App\Enums\StatusPermintaan::from($status);
@endphp

<span {{ $attributes->class(['status-badge', 'status-badge--'.$case->value]) }}>
    <span class="status-badge__dot" aria-hidden="true"></span>
    {{ $case->label() }}
</span>