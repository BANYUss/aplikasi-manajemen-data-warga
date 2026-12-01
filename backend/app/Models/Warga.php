<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

class Warga extends Model
{
    use HasFactory, SoftDeletes;

    protected $table = 'wargas';

    protected $fillable = [
        'kartu_keluarga_id',
        'nik',
        'nama_lengkap',
        'hubungan_keluarga',
        'jenis_kelamin',
        'tempat_lahir',
        'tanggal_lahir',
        'agama',
        'status_perkawinan',
        'pendidikan',
        'pekerjaan',
        'no_telepon',
        'status_warga',
        'tanggal_masuk',
        'foto_profil',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'kartu_keluarga_id' => 'integer',
            'tanggal_lahir' => 'date',
            'tanggal_masuk' => 'date',
        ];
    }

    /**
     * Setiap Warga terdaftar pada tepat satu Kartu Keluarga.
     *
     * @return BelongsTo<KartuKeluarga, $this>
     */
    public function kartuKeluarga(): BelongsTo
    {
        return $this->belongsTo(KartuKeluarga::class, 'kartu_keluarga_id');
    }
}
