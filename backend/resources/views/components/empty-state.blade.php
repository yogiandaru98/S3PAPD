@props(['icon' => 'inbox', 'title' => 'Belum ada data', 'message' => null])

<div {{ $attributes->class(['empty-state']) }}>
    <span class="empty-state__icon"><x-icon :name="$icon" :size="24" /></span>
    <div>
        <p class="empty-state__title">{{ $title }}</p>
        @if($message)
            <p class="empty-state__message">{{ $message }}</p>
        @endif
    </div>
    @isset($action)
        <div class="empty-state__action">{{ $action }}</div>
    @endisset
</div>