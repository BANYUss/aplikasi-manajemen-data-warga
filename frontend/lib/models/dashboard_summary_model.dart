import '../core/utils/json_parsers.dart';
import 'activity_log_model.dart';

class DashboardSummaryModel {
  const DashboardSummaryModel({
    required this.totalKk,
    required this.totalWarga,
    required this.totalLakiLaki,
    required this.totalPerempuan,
    required this.totalAktif,
    required this.totalPindah,
    required this.totalMeninggal,
    this.recentActivities = const [],
  });

  final int totalKk;
  final int totalWarga;
  final int totalLakiLaki;
  final int totalPerempuan;
  final int totalAktif;
  final int totalPindah;
  final int totalMeninggal;
  final List<ActivityLogModel> recentActivities;

  bool get isEmpty =>
      totalKk == 0 && totalWarga == 0 && recentActivities.isEmpty;

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawActivities = json['recent_activities'];
    final parsedActivities = rawActivities is List
        ? rawActivities
            .map(JsonParsers.asMap)
            .whereType<Map<String, dynamic>>()
            .map(ActivityLogModel.fromJson)
            .toList()
        : const <ActivityLogModel>[];

    return DashboardSummaryModel(
      totalKk: JsonParsers.parseInt(json['total_kk']),
      totalWarga: JsonParsers.parseInt(json['total_warga']),
      totalLakiLaki: JsonParsers.parseInt(json['total_laki_laki']),
      totalPerempuan: JsonParsers.parseInt(json['total_perempuan']),
      totalAktif: JsonParsers.parseInt(json['total_aktif']),
      totalPindah: JsonParsers.parseInt(json['total_pindah']),
      totalMeninggal: JsonParsers.parseInt(json['total_meninggal']),
      recentActivities: parsedActivities,
    );
  }
}
