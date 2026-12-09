<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('lampiran', function (Blueprint $table) {
            $table->id();
            $table->foreignId('permintaan_id')
                ->constrained('permintaan')
                ->cascadeOnDelete();
            $table->string('nama_file');
            $table->string('path');
            $table->unsignedInteger('ukuran');
            $table->string('tipe', 100);
            $table->timestamps();

            $table->index('permintaan_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('lampiran');
    }
};
