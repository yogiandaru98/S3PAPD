<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('progres_pekerjaan', function (Blueprint $table) {
            $table->id();
            $table->foreignId('permintaan_id')
                ->constrained('permintaan')
                ->cascadeOnDelete();
            $table->foreignId('user_id')
                ->constrained('users')
                ->restrictOnDelete();
            $table->text('catatan');
            $table->unsignedTinyInteger('persentase')->nullable();
            $table->timestamp('created_at')->nullable();

            $table->index(['permintaan_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('progres_pekerjaan');
    }
};
