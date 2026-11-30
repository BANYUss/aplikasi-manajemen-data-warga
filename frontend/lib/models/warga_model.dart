class WargaModel {
  const WargaModel({
    required this.id,
    required this.kartuKeluargaId,
    required this.nik,
    required this.namaLengkap,
    required this.hubunganKeluarga,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.agama,
    required this.statusPerkawinan,
    required this.pendidikan,
    required this.pekerjaan,
    this.noTelepon,
    required this.statusWarga,
    required this.tanggalMasuk,
    this.fotoProfil,
    this.fotoProfilUrl,
  });

  final int id;
  final int kartuKeluargaId;
  final String nik;
  final String namaLengkap;
  final String hubunganKeluarga;
  final String jenisKelamin;
  final String tempatLahir;
  final String tanggalLahir;
  final String agama;
  final String statusPerkawinan;
  final String pendidikan;
  final String pekerjaan;
  final String? noTelepon;
  final String statusWarga;
  final String tanggalMasuk;
  final String? fotoProfil;
  final String? fotoProfilUrl;

  factory WargaModel.fromJson(Map<String, dynamic> json) {
    return WargaModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      kartuKeluargaId: (json['kartu_keluarga_id'] as num?)?.toInt() ?? 0,
      nik: json['nik']?.toString() ?? '',
      namaLengkap: json['nama_lengkap']?.toString() ?? '',
      hubunganKeluarga: json['hubungan_keluarga']?.toString() ?? '',
      jenisKelamin: json['jenis_kelamin']?.toString() ?? '',
      tempatLahir: json['tempat_lahir']?.toString() ?? '',
      tanggalLahir: json['tanggal_lahir']?.toString() ?? '',
      agama: json['agama']?.toString() ?? '',
      statusPerkawinan: json['status_perkawinan']?.toString() ?? '',
      pendidikan: json['pendidikan']?.toString() ?? '',
      pekerjaan: json['pekerjaan']?.toString() ?? '',
      noTelepon: json['no_telepon']?.toString(),
      statusWarga: json['status_warga']?.toString() ?? 'Aktif',
      tanggalMasuk: json['tanggal_masuk']?.toString() ?? '',
      fotoProfil: json['foto_profil']?.toString(),
      fotoProfilUrl: json['foto_profil_url']?.toString(),
    );
  }
}
