<?php

namespace App\Http\Controllers\Api;

use App\Enums\JenisPerangkatDaerah;
use App\Enums\JenisPermintaan;
use App\Enums\Peran;
use App\Enums\Prioritas;
use App\Enums\StatusPermintaan;
use App\Http\Controllers\Controller;
use App\Http\Resources\PerangkatDaerahResource;
use App\Models\PerangkatDaerah;
use App\Models\User;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PilihanController extends Controller
{
    public function __invoke(Request $request): JsonResponse
    {
        $admin = $request->user()->isAdmin();

        $data = [
            'jenis' => $this->opsi(JenisPermintaan::options()),
            'prioritas' => $this->opsi(Prioritas::options()),
            'status' => $this->opsi(StatusPermintaan::options()),
            'jenis_perangkat_daerah' => $this->opsi(JenisPerangkatDaerah::options()),
            'peran' => $admin ? $this->opsi(Peran::options()) : [],
            'perangkat_daerah' => $admin
                ? PerangkatDaerahResource::collection(
                    PerangkatDaerah::query()->withCount(['users', 'permintaan'])->orderBy('nama')->get()
                )->resolve()
                : [],
            'developer' => $admin
                ? User::query()
                    ->where('peran', Peran::Developer->value)
                    ->withCount(['permintaanDitugaskan as tugas_aktif' => fn ($query) => $query
                        ->whereIn('status', [StatusPermintaan::Disetujui->value, StatusPermintaan::Dikerjakan->value])])
                    ->orderBy('nama')
                    ->get()
                    ->map(fn (User $developer) => [
                        'id' => $developer->id,
                        'nama' => $developer->nama,
                        'tugas_aktif' => $developer->tugas_aktif,
                    ])
                    ->values()
                : [],
        ];

        return ApiResponse::sukses($data, 'Pilihan formulir berhasil diambil.');
    }

    /**
     * @param  array<string, string>  $options
     * @return array<int, array{value: string, label: string}>
     */
    private function opsi(array $options): array
    {
        $hasil = [];
        foreach ($options as $value => $label) {
            $hasil[] = ['value' => $value, 'label' => $label];
        }

        return $hasil;
    }
}