import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/dashboard_summary_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/state_views.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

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
    if (summary == null || summary.isEmpty) {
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

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          context.read<DashboardProvider>().fetchSummary(silent: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (provider.errorMessage != null) ...[
            _InlineRefreshErrorBanner(
              message: provider.errorMessage!,
              onRetry: () => context.read<DashboardProvider>().fetchSummary(),
            ),
            const SizedBox(height: 12),
          ],
          _SectionHeader(
            title: 'Ringkasan Kependudukan',
            subtitle: 'Data aktual dihitung langsung dari basis data.',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _PrimaryMetricCard(
                  label: 'Total KK',
                  value: summary.totalKk,
                  icon: Icons.home_work_outlined,
                  accentColor: AppColors.primary,
                  accentBackground: AppColors.primarySoft,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PrimaryMetricCard(
                  label: 'Total Warga',
                  value: summary.totalWarga,
                  icon: Icons.people_outline,
                  accentColor: AppColors.textPrimary,
                  accentBackground: AppColors.neutralSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CompactMetricCard(
                  label: 'Laki-laki',
                  value: summary.totalLakiLaki,
                  percentage: AppFormatters.percentage(
                    summary.totalLakiLaki,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CompactMetricCard(
                  label: 'Perempuan',
                  value: summary.totalPerempuan,
                  percentage: AppFormatters.percentage(
                    summary.totalPerempuan,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.rose,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _CompactMetricCard(
                  label: 'Aktif',
                  value: summary.totalAktif,
                  percentage: AppFormatters.percentage(
                    summary.totalAktif,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactMetricCard(
                  label: 'Pindah',
                  value: summary.totalPindah,
                  percentage: AppFormatters.percentage(
                    summary.totalPindah,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CompactMetricCard(
                  label: 'Meninggal',
                  value: summary.totalMeninggal,
                  percentage: AppFormatters.percentage(
                    summary.totalMeninggal,
                    summary.totalWarga,
                  ),
                  indicatorColor: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const _SectionHeader(
            title: 'Visualisasi Statistik',
            subtitle: 'Proporsi jenis kelamin dan status administrasi warga.',
          ),
          const SizedBox(height: 12),
          _GenderCompositionCard(summary: summary),
          const SizedBox(height: 12),
          _StatusCompositionCard(summary: summary),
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

class _PrimaryMetricCard extends StatelessWidget {
  const _PrimaryMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.accentBackground,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color accentColor;
  final Color accentBackground;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accentBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: accentColor),
              ),
              const SizedBox(width: 10),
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
          const SizedBox(height: 14),
          Text(
            AppFormatters.number(value),
            style: AppTheme.tabularStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMetricCard extends StatelessWidget {
  const _CompactMetricCard({
    required this.label,
    required this.value,
    required this.percentage,
    required this.indicatorColor,
  });

  final String label;
  final int value;
  final String percentage;
  final Color indicatorColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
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
                  borderRadius: BorderRadius.circular(2),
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
          const SizedBox(height: 10),
          Text(
            AppFormatters.number(value),
            style: AppTheme.tabularStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            percentage,
            style: AppTheme.tabularStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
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
    final minSteps = 4;
    final neededSteps = maxCount <= 0
        ? minSteps
        : (maxCount / interval).floor() + 1;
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
