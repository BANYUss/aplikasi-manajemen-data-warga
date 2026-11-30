<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('wargas', function (Blueprint $table) {
            $table->id();
            $table->foreignId('kartu_keluarga_id')
                ->constrained('kartu_keluargas')
                ->cascadeOnUpdate()
                ->restrictOnDelete();
            $table->string('nik', 16)->unique();
            $table->string('nama_lengkap', 150);
            $table->string('hubungan_keluarga', 50);
            $table->enum('jenis_kelamin', ['Laki-laki', 'Perempuan']);
            $table->string('tempat_lahir', 100);
            $table->date('tanggal_lahir');
            $table->string('agama', 50);
            $table->string('status_perkawinan', 50);
            $table->string('pendidikan', 50);
            $table->string('pekerjaan', 100);
            $table->string('no_telepon', 20)->nullable();
            $table->enum('status_warga', ['Aktif', 'Pindah', 'Meninggal'])->default('Aktif');
            $table->date('tanggal_masuk');
            $table->string('foto_profil', 255)->nullable();
            $table->timestamps();
            $table->softDeletes();

            $table->index('jenis_kelamin');
            $table->index('status_warga');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('wargas');
    }
};
