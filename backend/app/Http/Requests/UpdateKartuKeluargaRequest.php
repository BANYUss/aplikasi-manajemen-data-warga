<?php

namespace App\Http\Requests;

use App\Models\KartuKeluarga;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateKartuKeluargaRequest extends FormRequest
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
        $kartuKeluarga = $this->route('kartu_keluarga');
        $ignoreId = $kartuKeluarga instanceof KartuKeluarga ? $kartuKeluarga->id : $kartuKeluarga;

        return [
            'nomor_kk' => [
                'required',
                'digits:16',
                Rule::unique('kartu_keluargas', 'nomor_kk')
                    ->ignore($ignoreId)
                    ->withoutTrashed(),
            ],
            'nama_kepala_keluarga' => ['required', 'string', 'max:150'],
            'alamat' => ['required', 'string'],
            'rt' => ['required', 'string', 'max:5'],
            'rw' => ['required', 'string', 'max:5'],
            'kelurahan' => ['required', 'string', 'max:100'],
            'kecamatan' => ['required', 'string', 'max:100'],
            'kota_kabupaten' => ['required', 'string', 'max:100'],
            'provinsi' => ['required', 'string', 'max:100'],
            'kode_pos' => ['nullable', 'string', 'max:10'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'nomor_kk.required' => 'Nomor KK wajib diisi.',
            'nomor_kk.digits' => 'Nomor KK harus terdiri dari tepat 16 digit angka.',
            'nomor_kk.unique' => 'Nomor KK sudah terdaftar.',
            'nama_kepala_keluarga.required' => 'Nama kepala keluarga wajib diisi.',
            'alamat.required' => 'Alamat wajib diisi.',
            'rt.required' => 'RT wajib diisi.',
            'rw.required' => 'RW wajib diisi.',
            'kelurahan.required' => 'Kelurahan wajib diisi.',
            'kecamatan.required' => 'Kecamatan wajib diisi.',
            'kota_kabupaten.required' => 'Kota/Kabupaten wajib diisi.',
            'provinsi.required' => 'Provinsi wajib diisi.',
        ];
    }
}
