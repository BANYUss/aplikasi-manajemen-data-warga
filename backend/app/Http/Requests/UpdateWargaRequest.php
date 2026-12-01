<?php

namespace App\Http\Requests;

use App\Models\Warga;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateWargaRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        $warga = $this->route('warga');
        $ignoreId = $warga instanceof Warga ? $warga->id : $warga;

        return [
            'kartu_keluarga_id' => [
                'required',
                'integer',
                Rule::exists('kartu_keluargas', 'id')->withoutTrashed(),
            ],
            'nik' => [
                'required',
                'digits:16',
                Rule::unique('wargas', 'nik')->ignore($ignoreId),
            ],
            'nama_lengkap' => ['required', 'string', 'max:150'],
            'hubungan_keluarga' => ['required', 'string', Rule::in(['Kepala Keluarga', 'Istri', 'Anak', 'Lainnya'])],
            'jenis_kelamin' => ['required', Rule::in(['Laki-laki', 'Perempuan'])],
            'tempat_lahir' => ['required', 'string', 'max:100'],
            'tanggal_lahir' => ['required', 'date'],
            'agama' => ['required', 'string', 'max:50'],
            'status_perkawinan' => ['required', 'string', 'max:50'],
            'pendidikan' => ['required', 'string', 'max:50'],
            'pekerjaan' => ['required', 'string', 'max:100'],
            'no_telepon' => ['nullable', 'string', 'max:20'],
            'status_warga' => ['required', Rule::in(['Aktif', 'Pindah', 'Meninggal'])],
            'tanggal_masuk' => ['required', 'date'],
            'foto_profil' => ['nullable', 'image', 'mimes:jpg,jpeg,png,webp', 'max:2048'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'kartu_keluarga_id.required' => 'Kartu Keluarga wajib dipilih.',
            'kartu_keluarga_id.exists' => 'Kartu Keluarga yang dipilih tidak ditemukan.',
            'nik.required' => 'NIK wajib diisi.',
            'nik.digits' => 'NIK harus terdiri dari tepat 16 digit angka.',
            'nik.unique' => 'NIK sudah terdaftar.',
            'nama_lengkap.required' => 'Nama lengkap wajib diisi.',
            'hubungan_keluarga.required' => 'Hubungan dalam keluarga wajib diisi.',
            'hubungan_keluarga.in' => 'Hubungan keluarga harus salah satu dari: Kepala Keluarga, Istri, Anak, Lainnya.',
            'jenis_kelamin.required' => 'Jenis kelamin wajib dipilih.',
            'jenis_kelamin.in' => 'Jenis kelamin harus Laki-laki atau Perempuan.',
            'tempat_lahir.required' => 'Tempat lahir wajib diisi.',
            'tanggal_lahir.required' => 'Tanggal lahir wajib diisi.',
            'tanggal_lahir.date' => 'Format tanggal lahir tidak valid.',
            'agama.required' => 'Agama wajib diisi.',
            'status_perkawinan.required' => 'Status perkawinan wajib diisi.',
            'pendidikan.required' => 'Pendidikan wajib diisi.',
            'pekerjaan.required' => 'Pekerjaan wajib diisi.',
            'status_warga.required' => 'Status warga wajib dipilih.',
            'status_warga.in' => 'Status warga harus Aktif, Pindah, atau Meninggal.',
            'tanggal_masuk.required' => 'Tanggal masuk wajib diisi.',
            'tanggal_masuk.date' => 'Format tanggal masuk tidak valid.',
            'foto_profil.image' => 'Foto profil harus berupa file gambar.',
            'foto_profil.mimes' => 'Foto profil harus berformat jpg, jpeg, png, atau webp.',
            'foto_profil.max' => 'Ukuran foto profil maksimal 2 MB.',
        ];
    }
}
