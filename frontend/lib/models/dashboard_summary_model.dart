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
      totalKk: (json['total_kk'] as num?)?.toInt() ?? 0,
      totalWarga: (json['total_warga'] as num?)?.toInt() ?? 0,
      totalLakiLaki: (json['total_laki_laki'] as num?)?.toInt() ?? 0,
      totalPerempuan: (json['total_perempuan'] as num?)?.toInt() ?? 0,
      totalAktif: (json['total_aktif'] as num?)?.toInt() ?? 0,
      totalPindah: (json['total_pindah'] as num?)?.toInt() ?? 0,
      totalMeninggal: (json['total_meninggal'] as num?)?.toInt() ?? 0,
    );
  }
}
