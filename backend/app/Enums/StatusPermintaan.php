<?php

namespace App\Enums;

enum StatusPermintaan: string
{
    case Diajukan = 'diajukan';
    case Diverifikasi = 'diverifikasi';
    case Ditolak = 'ditolak';
    case Disetujui = 'disetujui';
    case Dikerjakan = 'dikerjakan';
    case Selesai = 'selesai';

    public function label(): string
    {
        return match ($this) {
            self::Diajukan => 'Diajukan',
            self::Diverifikasi => 'Diverifikasi',
            self::Ditolak => 'Ditolak',
            self::Disetujui => 'Disetujui',
            self::Dikerjakan => 'Dikerjakan',
            self::Selesai => 'Selesai',
        };
    }

    public function warna(): string
    {
        return match ($this) {
            self::Diajukan => 'secondary',
            self::Diverifikasi => 'info',
            self::Ditolak => 'danger',
            self::Disetujui => 'primary',
            self::Dikerjakan => 'warning',
            self::Selesai => 'success',
        };
    }

    public function isFinal(): bool
    {
        return in_array($this, [self::Ditolak, self::Selesai], true);
    }

    /** @return array<string, string> */
    public static function options(): array
    {
        $options = [];
        foreach (self::cases() as $case) {
            $options[$case->value] = $case->label();
        }

        return $options;
    }
}
