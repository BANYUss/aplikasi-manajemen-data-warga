import '../core/utils/json_parsers.dart';
import 'warga_model.dart';

class KartuKeluargaModel {
  const KartuKeluargaModel({
    required this.id,
    required this.nomorKk,
    required this.namaKepalaKeluarga,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.kelurahan,
    required this.kecamatan,
    required this.kotaKabupaten,
    required this.provinsi,
    this.kodePos,
    this.jumlahAnggota = 0,
    this.wargas = const [],
  });

  final int id;
  final String nomorKk;
  final String namaKepalaKeluarga;
  final String alamat;
  final String rt;
  final String rw;
  final String kelurahan;
  final String kecamatan;
  final String kotaKabupaten;
  final String provinsi;
  final String? kodePos;
  final int jumlahAnggota;
  final List<WargaModel> wargas;

  String get rtRwFormatted => 'RT $rt / RW $rw';

  String get alamatRingkas => '$alamat, RT $rt/RW $rw, $kelurahan';

  String get alamatLengkap {
    final parts = <String>[
      alamat,
      'RT $rt / RW $rw',
      'Kel. $kelurahan',
      'Kec. $kecamatan',
      kotaKabupaten,
      provinsi,
      if (kodePos != null && kodePos!.trim().isNotEmpty) kodePos!.trim(),
    ];
    return parts.join(', ');
  }

  factory KartuKeluargaModel.fromJson(Map<String, dynamic> json) {
    final rawWargas = json['wargas'];
    final parsedWargas = rawWargas is List
        ? rawWargas
            .map(JsonParsers.asMap)
            .whereType<Map<String, dynamic>>()
            .map(WargaModel.fromJson)
            .toList()
        : const <WargaModel>[];

    final rawCount = JsonParsers.parseNullableInt(json['jumlah_anggota']);

    return KartuKeluargaModel(
      id: JsonParsers.parseInt(json['id']),
      nomorKk: json['nomor_kk']?.toString() ?? '',
      namaKepalaKeluarga: json['nama_kepala_keluarga']?.toString() ?? '',
      alamat: json['alamat']?.toString() ?? '',
      rt: json['rt']?.toString() ?? '',
      rw: json['rw']?.toString() ?? '',
      kelurahan: json['kelurahan']?.toString() ?? '',
      kecamatan: json['kecamatan']?.toString() ?? '',
      kotaKabupaten: json['kota_kabupaten']?.toString() ?? '',
      provinsi: json['provinsi']?.toString() ?? '',
      kodePos: json['kode_pos']?.toString(),
      jumlahAnggota: rawCount ?? parsedWargas.length,
      wargas: parsedWargas,
    );
  }
}

class KartuKeluargaPayload {
  const KartuKeluargaPayload({
    required this.nomorKk,
    required this.namaKepalaKeluarga,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.kelurahan,
    required this.kecamatan,
    required this.kotaKabupaten,
    required this.provinsi,
    this.kodePos,
  });

  final String nomorKk;
  final String namaKepalaKeluarga;
  final String alamat;
  final String rt;
  final String rw;
  final String kelurahan;
  final String kecamatan;
  final String kotaKabupaten;
  final String provinsi;
  final String? kodePos;

  Map<String, dynamic> toJson() {
    final cleanKodePos = kodePos?.trim();
    return {
      'nomor_kk': nomorKk.trim(),
      'nama_kepala_keluarga': namaKepalaKeluarga.trim(),
      'alamat': alamat.trim(),
      'rt': rt.trim(),
      'rw': rw.trim(),
      'kelurahan': kelurahan.trim(),
      'kecamatan': kecamatan.trim(),
      'kota_kabupaten': kotaKabupaten.trim(),
      'provinsi': provinsi.trim(),
      'kode_pos':
          (cleanKodePos == null || cleanKodePos.isEmpty) ? null : cleanKodePos,
    };
  }
}
