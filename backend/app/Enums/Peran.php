<?php

namespace App\Enums;

enum Peran: string
{
    case Admin = 'admin';
    case Developer = 'developer';
    case Operator = 'operator';

    public function label(): string
    {
        return match ($this) {
            self::Admin => 'Admin Diskominfo',
            self::Developer => 'Developer',
            self::Operator => 'Operator Perangkat Daerah',
        };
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
