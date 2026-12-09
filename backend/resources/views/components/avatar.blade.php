@props(['nama' => '', 'size' => 'md', 'tone' => 'brand'])

@php
    $kata = preg_split('/\s+/', trim((string) $nama));
    $inisial = collect($kata)->filter()->take(2)->map(fn ($k) => mb_strtoupper(mb_substr($k, 0, 1)))->implode('');
    $inisial = $inisial !== '' ? $inisial : '?';
@endphp

<span {{ $attributes->class(['avatar', 'avatar--'.$size, 'avatar--'.$tone]) }} aria-hidden="true">{{ $inisial }}</span>