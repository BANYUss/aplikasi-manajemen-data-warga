import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity_log_model.dart';
import '../../models/dashboard_summary_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/state_views.dart';
import '../kartu_keluarga/kartu_keluarga_form_screen.dart';
import '../warga/warga_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    this.onNavigateToWarga,
  });

  final VoidCallback? onNavigateToWarga;

  Future<void> _openTambahKk(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const KartuKeluargaCreateScreen(),
      ),
    );
    if (created == true && context.mounted) {
      context.read<DashboardProvider>().fetchSummary(silent: true);
    }
  }

  Future<void> _openTambahWarga(BuildContext context) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const WargaCreateScreen(),
      ),
    );
    if (created == true && context.mounted) {
      context.read<DashboardProvider>().fetchSummary(silent: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final userName =
        context.select<AuthProvider, String>((auth) => auth.user?.name ?? '');

    if (provider.isLoading && provider.summary == null) {
      return const AppLoadingView(message: 'Memuat ringkasan data warga...');
    }

    if (provider.errorMessage != null && provider.summary == null) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: () => context.read<DashboardProvider>().fetchSummary(),
      );
    }

    final summary = provider.summary;
    if (summary == null) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => context.read<DashboardProvider>().fetchSummary(),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: AppEmptyView(
                  icon: Icons.bar_chart_outlined,
                  title: 'Belum Ada Data Kependudukan',
                  description:
                      'Tambahkan data Kartu Keluarga dan Warga untuk melihat ringkasan metrik dan grafik statistik.',
                  actionLabel: 'Muat Ulang',
                  onAction: () =>
                      context.read<DashboardProvider>().fetchSummary(),
                ),
              ),
            );
          },
        ),
      );
    }

    final now = DateTime.now();
    final greeting = AppFormatters.greetingByTime(now);
    final displayGreeting =
        userName.trim().isNotEmpty ? '$greeting, $userName' : greeting;
    final formattedDate = AppFormatters.formatIndonesianFullDate(now);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          context.read<DashboardProvider>().fetchSummary(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          if (provider.errorMessage != null) ...[
            _InlineRefreshErrorBanner(
              message: provider.errorMessage!,
              onRetry: () => context.read<DashboardProvider>().fetchSummary(),
            ),
            const SizedBox(height: 12),
          ],

          // Human-centered greeting & today's Indonesian date
          _GreetingHeader(
            greetingTitle: displayGreeting,
            dateText: formattedDate,
          ),
          const SizedBox(height: 16),

          // Unified Emerald-Teal Hero Card (Total Warga + Total KK)
          _HeroSummaryCard(
            totalWarga: summary.totalWarga,
            totalKk: summary.totalKk,
          ),
          const SizedBox(height: 14),

          // Quick Actions Row (3 shortcuts)
          _QuickActionsRow(
            onTambahKk: () => _openTambahKk(context),
            onTambahWarga: () => _openTambahWarga(context),
            onLihatWarga: onNavigateToWarga,
          ),
          const SizedBox(height: 16),

          // Compact Status Summary Row (Aktif, Pindah, Meninggal)
          Row(
            children: [
              Expanded(
                child: _CompactStatusCard(
                  label: 'Aktif',
                  value: summary.totalAktif,
                  percentage: AppFormatters.percentage(
                    summary.totalAktif,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.success,
                  softBg: AppColors.successSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactStatusCard(
                  label: 'Pindah',
                  value: summary.totalPindah,
                  percentage: AppFormatters.percentage(
                    summary.totalPindah,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.warning,
                  softBg: AppColors.warningSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactStatusCard(
                  label: 'Meninggal',
                  value: summary.totalMeninggal,
                  percentage: AppFormatters.percentage(
                    summary.totalMeninggal,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.danger,
                  softBg: AppColors.dangerSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          const _SectionHeader(
            title: 'Visualisasi Statistik',
            subtitle: 'Proporsi jenis kelamin dan status administrasi warga.',
          ),
          const SizedBox(height: 12),
          _GenderCompositionCard(summary: summary),
          const SizedBox(height: 12),
          _StatusCompositionCard(summary: summary),
          const SizedBox(height: 22),

          const _SectionHeader(
            title: 'Aktivitas Terbaru',
            subtitle: 'Riwayat perubahan data Kartu Keluarga dan Warga.',
          ),
          const SizedBox(height: 12),
          _RecentActivitiesCard(activities: summary.recentActivities),
        ],
      ),
    );
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({
    required this.greetingTitle,
    required this.dateText,
  });

  final String greetingTitle;
  final String dateText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greetingTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: 13,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              dateText,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12.5,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroSummaryCard extends StatelessWidget {
  const _HeroSummaryCard({
    required this.totalWarga,
    required this.totalKk,
  });

  final int totalWarga;
  final int totalKk;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF064E3B),
              Color(0xFF0F766E),
              Color(0xFF0D9488),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -32,
              right: -24,
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -36,
              left: 96,
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Ringkasan Data Wilayah',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF6EE7B7),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Aktual',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroMetricItem(
                          icon: Icons.people_outline,
                          label: 'Total Warga',
                          value: totalWarga,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 52,
                        margin: const EdgeInsets.symmetric(horizontal: 14),
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                      Expanded(
                        child: _HeroMetricItem(
                          icon: Icons.home_work_outlined,
                          label: 'Total KK',
                          value: totalKk,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMetricItem extends StatelessWidget {
  const _HeroMetricItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 20, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppFormatters.number(value),
                style: AppTheme.tabularStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  const _QuickActionsRow({
    required this.onTambahKk,
    required this.onTambahWarga,
    required this.onLihatWarga,
  });

  final VoidCallback onTambahKk;
  final VoidCallback onTambahWarga;
  final VoidCallback? onLihatWarga;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.add_home_work_outlined,
            label: 'Tambah KK',
            iconColor: AppColors.primary,
            iconBg: AppColors.primarySoft,
            onTap: onTambahKk,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.person_add_alt_1_outlined,
            label: 'Tambah Warga',
            iconColor: AppColors.info,
            iconBg: AppColors.infoSoft,
            onTap: onTambahWarga,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.picture_as_pdf_outlined,
            label: 'Warga & PDF',
            iconColor: AppColors.warning,
            iconBg: AppColors.warningSoft,
            onTap: onLihatWarga,
          ),
        ),
      ],
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.iconBg,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 2),
        Text(subtitle, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _CompactStatusCard extends StatelessWidget {
  const _CompactStatusCard({
    required this.label,
    required this.value,
    required this.percentage,
    required this.indicatorColor,
    required this.softBg,
  });

  final String label;
  final int value;
  final String percentage;
  final Color indicatorColor;
  final Color softBg;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: indicatorColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                AppFormatters.number(value),
                style: AppTheme.tabularStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    percentage,
                    style: AppTheme.tabularStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: indicatorColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GenderCompositionCard extends StatelessWidget {
  const _GenderCompositionCard({required this.summary});

  final DashboardSummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final total = summary.totalWarga;
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Komposisi Jenis Kelamin',
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Distribusi warga berdasarkan jenis kelamin terdaftar.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          if (total == 0)
            const _EmptyChartNote()
          else
            Row(
              children: [
                SizedBox(
                  width: 148,
                  height: 148,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 2,
                          centerSpaceRadius: 42,
                          startDegreeOffset: -90,
                          pieTouchData: PieTouchData(enabled: false),
                          sections: [
                            if (summary.totalLakiLaki > 0)
                              PieChartSectionData(
                                value: summary.totalLakiLaki.toDouble(),
                                color: AppColors.info,
                                radius: 24,
                                showTitle: false,
                              ),
                            if (summary.totalPerempuan > 0)
                              PieChartSectionData(
                                value: summary.totalPerempuan.toDouble(),
                                color: AppColors.rose,
                                radius: 24,
                                showTitle: false,
                              ),
                          ],
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppFormatters.number(total),
                            style: AppTheme.tabularStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Warga',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LegendItem(
                        color: AppColors.info,
                        label: 'Laki-laki',
                        count: summary.totalLakiLaki,
                        percentage: AppFormatters.percentage(
                          summary.totalLakiLaki,
                          total,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _LegendItem(
                        color: AppColors.rose,
                        label: 'Perempuan',
                        count: summary.totalPerempuan,
                        percentage: AppFormatters.percentage(
                          summary.totalPerempuan,
                          total,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StatusCompositionCard extends StatelessWidget {
  const _StatusCompositionCard({required this.summary});

  final DashboardSummaryModel summary;

  double _computeNiceInterval(int maxCount) {
    if (maxCount <= 4) return 1;
    if (maxCount <= 8) return 2;
    if (maxCount <= 12) return 4;
    if (maxCount <= 20) return 5;
    final raw = (maxCount / 4).ceil();
    final step = ((raw + 4) ~/ 5) * 5;
    return step.toDouble();
  }

  double _computeNiceMaxY(int maxCount, double interval) {
    const minSteps = 4;
    final neededSteps =
        maxCount <= 0 ? minSteps : (maxCount / interval).floor() + 1;
    final steps = math.max(minSteps, neededSteps);
    return steps * interval;
  }

  @override
  Widget build(BuildContext context) {
    final total = summary.totalWarga;
    final theme = Theme.of(context);
    final maxCount = [
      summary.totalAktif,
      summary.totalPindah,
      summary.totalMeninggal,
    ].reduce(math.max);
    final interval = _computeNiceInterval(maxCount);
    final maxY = _computeNiceMaxY(maxCount, interval);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Komposisi Status Warga',
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            'Perbandingan jumlah warga Aktif, Pindah, dan Meninggal.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 18),
          if (total == 0)
            const _EmptyChartNote()
          else ...[
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(enabled: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: interval,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppColors.border,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: const Border(
                      bottom: BorderSide(color: AppColors.border, width: 1),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: interval,
                        getTitlesWidget: (value, meta) {
                          if (value != value.roundToDouble() ||
                              (value % interval).abs() > 0.001) {
                            return const SizedBox.shrink();
                          }
                          return Text(
                            value.toInt().toString(),
                            style: AppTheme.tabularStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          const labels = ['Aktif', 'Pindah', 'Meninggal'];
                          final idx = value.toInt();
                          if (idx < 0 || idx >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              labels[idx],
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    _buildBarGroup(0, summary.totalAktif, AppColors.success),
                    _buildBarGroup(1, summary.totalPindah, AppColors.warning),
                    _buildBarGroup(2, summary.totalMeninggal, AppColors.danger),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _CompactLegend(
                    color: AppColors.success,
                    label: 'Aktif',
                    count: summary.totalAktif,
                    percentage: AppFormatters.percentage(
                      summary.totalAktif,
                      total,
                    ),
                  ),
                ),
                Expanded(
                  child: _CompactLegend(
                    color: AppColors.warning,
                    label: 'Pindah',
                    count: summary.totalPindah,
                    percentage: AppFormatters.percentage(
                      summary.totalPindah,
                      total,
                    ),
                  ),
                ),
                Expanded(
                  child: _CompactLegend(
                    color: AppColors.danger,
                    label: 'Meninggal',
                    count: summary.totalMeninggal,
                    percentage: AppFormatters.percentage(
                      summary.totalMeninggal,
                      total,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  BarChartGroupData _buildBarGroup(int x, int count, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: count.toDouble(),
          color: color,
          width: 32,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
        ),
      ],
    );
  }
}

class _RecentActivitiesCard extends StatelessWidget {
  const _RecentActivitiesCard({required this.activities});

  final List<ActivityLogModel> activities;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (activities.isEmpty) {
      return AppCard(
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
        child: Column(
          children: [
            const Icon(
              Icons.history_outlined,
              size: 28,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 10),
            Text(
              'Belum Ada Aktivitas',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Aktivitas tambah, ubah, dan hapus data KK atau Warga akan tercatat otomatis di sini.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          indent: 58,
          endIndent: 16,
        ),
        itemBuilder: (context, index) {
          final log = activities[index];
          return _ActivityLogTile(log: log);
        },
      ),
    );
  }
}

class _ActivityLogTile extends StatelessWidget {
  const _ActivityLogTile({required this.log});

  final ActivityLogModel log;

  (IconData, Color, Color) _actionStyle(String action) {
    switch (action.toLowerCase()) {
      case 'created':
        return (
          Icons.add_circle_outline,
          AppColors.success,
          AppColors.successSoft,
        );
      case 'deleted':
        return (
          Icons.delete_outline,
          AppColors.danger,
          AppColors.dangerSoft,
        );
      case 'updated':
      default:
        return (
          Icons.edit_outlined,
          AppColors.info,
          AppColors.infoSoft,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, iconColor, bgColor) = _actionStyle(log.action);
    final relativeTime = AppFormatters.formatRelativeTime(log.createdAtDate);
    final isAdmin = log.userRole.toLowerCase() == 'admin';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      log.userName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: isAdmin
                            ? AppColors.primarySoft
                            : AppColors.infoSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        log.roleLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: isAdmin ? AppColors.primary : AppColors.info,
                        ),
                      ),
                    ),
                    Text(
                      '• $relativeTime',
                      style: AppTheme.tabularStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    required this.count,
    required this.percentage,
  });

  final Color color;
  final String label;
  final int count;
  final String percentage;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    AppFormatters.number(count),
                    style: AppTheme.tabularStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '($percentage)',
                    style: AppTheme.tabularStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactLegend extends StatelessWidget {
  const _CompactLegend({
    required this.color,
    required this.label,
    required this.count,
    required this.percentage,
  });

  final Color color;
  final String label;
  final int count;
  final String percentage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${AppFormatters.number(count)} ($percentage)',
          style: AppTheme.tabularStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _EmptyChartNote extends StatelessWidget {
  const _EmptyChartNote();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.canvas,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        'Belum ada data warga untuk ditampilkan pada grafik.',
        style: Theme.of(context).textTheme.bodySmall,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _InlineRefreshErrorBanner extends StatelessWidget {
  const _InlineRefreshErrorBanner({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dangerSoft,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppColors.danger),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
