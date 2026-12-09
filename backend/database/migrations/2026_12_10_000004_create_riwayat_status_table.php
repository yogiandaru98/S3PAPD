<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('riwayat_status', function (Blueprint $table) {
            $table->id();
            $table->foreignId('permintaan_id')
                ->constrained('permintaan')
                ->restrictOnDelete();
            $table->enum('status_dari', [
                'diajukan',
                'diverifikasi',
                'ditolak',
                'disetujui',
                'dikerjakan',
                'selesai',
            ])->nullable();
            $table->enum('status_ke', [
                'diajukan',
                'diverifikasi',
                'ditolak',
                'disetujui',
                'dikerjakan',
                'selesai',
            ]);
            $table->foreignId('user_id')
                ->constrained('users')
                ->restrictOnDelete();
            $table->text('catatan')->nullable();
            $table->timestamp('waktu');

            $table->index(['permintaan_id', 'waktu']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('riwayat_status');
    }
};
