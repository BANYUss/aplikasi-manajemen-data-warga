import 'package:dio/dio.dart';

import '../core/utils/formatters.dart';
import '../core/utils/json_parsers.dart';
import 'kartu_keluarga_model.dart';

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
    this.kartuKeluarga,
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
  final KartuKeluargaModel? kartuKeluarga;

  bool get hasFotoProfil =>
      fotoProfilUrl != null && fotoProfilUrl!.trim().isNotEmpty;

  String get initials {
    final parts = namaLengkap
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get ttlFormatted =>
      '$tempatLahir, ${AppFormatters.formatDate(tanggalLahir)}';

  String get tanggalMasukFormatted => AppFormatters.formatDate(tanggalMasuk);

  factory WargaModel.fromJson(Map<String, dynamic> json) {
    final parsedKkMap = JsonParsers.asMap(json['kartu_keluarga']);
    final parsedKk =
        parsedKkMap != null ? KartuKeluargaModel.fromJson(parsedKkMap) : null;

    return WargaModel(
      id: JsonParsers.parseInt(json['id']),
      kartuKeluargaId: JsonParsers.parseInt(json['kartu_keluarga_id']),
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
      kartuKeluarga: parsedKk,
    );
  }
}

class WargaPayload {
  const WargaPayload({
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
    this.fotoProfilPath,
  });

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
  final String? fotoProfilPath;

  Future<FormData> toFormData({bool isUpdate = false}) async {
    final cleanPhone = noTelepon?.trim() ?? '';
    final fields = <String, dynamic>{
      if (isUpdate) '_method': 'PUT',
      'kartu_keluarga_id': kartuKeluargaId.toString(),
      'nik': nik.trim(),
      'nama_lengkap': namaLengkap.trim(),
      'hubungan_keluarga': hubunganKeluarga.trim(),
      'jenis_kelamin': jenisKelamin.trim(),
      'tempat_lahir': tempatLahir.trim(),
      'tanggal_lahir': tanggalLahir.trim(),
      'agama': agama.trim(),
      'status_perkawinan': statusPerkawinan.trim(),
      'pendidikan': pendidikan.trim(),
      'pekerjaan': pekerjaan.trim(),
      'no_telepon': cleanPhone,
      'status_warga': statusWarga.trim(),
      'tanggal_masuk': tanggalMasuk.trim(),
    };

    if (fotoProfilPath != null && fotoProfilPath!.trim().isNotEmpty) {
      final path = fotoProfilPath!.trim();
      final segments = path.split(RegExp(r'[\\/]'));
      final fileName = segments.isNotEmpty && segments.last.isNotEmpty
          ? segments.last
          : 'foto_profil.jpg';
      fields['foto_profil'] = await MultipartFile.fromFile(
        path,
        filename: fileName,
      );
    }

    return FormData.fromMap(fields);
  }
}
