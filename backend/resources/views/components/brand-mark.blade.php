@props(['size' => 28])

<span {{ $attributes->class(['brand-mark']) }}>
    <svg width="{{ $size }}" height="{{ $size }}" viewBox="0 0 40 40" fill="none" aria-hidden="true" focusable="false">
        <rect x="0.75" y="0.75" width="38.5" height="38.5" rx="11.25" stroke="currentColor" stroke-opacity=".2" stroke-width="1.5"/>
        <path d="M11 28V19.5M20 28V13M29 28V21.5" stroke="currentColor" stroke-width="3.25" stroke-linecap="round"/>
        <circle cx="29" cy="11" r="2.6" fill="var(--cyan-400, #22D3EE)"/>
    </svg>
</span>