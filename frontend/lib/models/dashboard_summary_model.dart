import '../core/utils/json_parsers.dart';

class DashboardSummaryModel {
  const DashboardSummaryModel({
    required this.totalKk,
    required this.totalWarga,
    required this.totalLakiLaki,
    required this.totalPerempuan,
    required this.totalAktif,
    required this.totalPindah,
    required this.totalMeninggal,
  });

  final int totalKk;
  final int totalWarga;
  final int totalLakiLaki;
  final int totalPerempuan;
  final int totalAktif;
  final int totalPindah;
  final int totalMeninggal;

  bool get isEmpty => totalKk == 0 && totalWarga == 0;

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      totalKk: JsonParsers.parseInt(json['total_kk']),
      totalWarga: JsonParsers.parseInt(json['total_warga']),
      totalLakiLaki: JsonParsers.parseInt(json['total_laki_laki']),
      totalPerempuan: JsonParsers.parseInt(json['total_perempuan']),
      totalAktif: JsonParsers.parseInt(json['total_aktif']),
      totalPindah: JsonParsers.parseInt(json['total_pindah']),
      totalMeninggal: JsonParsers.parseInt(json['total_meninggal']),
    );
  }
}
