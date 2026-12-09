<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('permintaan', function (Blueprint $table) {
            $table->id();
            $table->string('nomor', 30)->unique();
            $table->string('judul');
            $table->enum('jenis', ['aplikasi_baru', 'pengembangan_fitur', 'perbaikan_bug']);
            $table->text('deskripsi');
            $table->date('target_tanggal');
            $table->enum('prioritas', ['rendah', 'sedang', 'tinggi'])->nullable();
            $table->enum('status', [
                'diajukan',
                'diverifikasi',
                'ditolak',
                'disetujui',
                'dikerjakan',
                'selesai',
            ])->default('diajukan');
            $table->foreignId('perangkat_daerah_id')
                ->constrained('perangkat_daerah')
                ->restrictOnDelete();
            $table->foreignId('pemohon_id')
                ->constrained('users')
                ->restrictOnDelete();
            $table->foreignId('developer_id')
                ->nullable()
                ->constrained('users')
                ->restrictOnDelete();
            $table->timestamps();
            $table->softDeletes();

            $table->index('status');
            $table->index('target_tanggal');
            $table->index(['perangkat_daerah_id', 'status']);
            $table->index(['developer_id', 'status']);
            $table->index(['status', 'prioritas']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('permintaan');
    }
};
