<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class WargaResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => (int) $this->id,
            'kartu_keluarga_id' => (int) $this->kartu_keluarga_id,
            'nik' => $this->nik,
            'nama_lengkap' => $this->nama_lengkap,
            'hubungan_keluarga' => $this->hubungan_keluarga,
            'jenis_kelamin' => $this->jenis_kelamin,
            'tempat_lahir' => $this->tempat_lahir,
            'tanggal_lahir' => $this->tanggal_lahir?->format('Y-m-d'),
            'agama' => $this->agama,
            'status_perkawinan' => $this->status_perkawinan,
            'pendidikan' => $this->pendidikan,
            'pekerjaan' => $this->pekerjaan,
            'no_telepon' => $this->no_telepon,
            'status_warga' => $this->status_warga,
            'tanggal_masuk' => $this->tanggal_masuk?->format('Y-m-d'),
            'foto_profil' => $this->foto_profil,
            'foto_profil_url' => $this->foto_profil
                ? url('storage/' . ltrim($this->foto_profil, '/'))
                : null,
            'kartu_keluarga' => new KartuKeluargaResource($this->whenLoaded('kartuKeluarga')),
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
