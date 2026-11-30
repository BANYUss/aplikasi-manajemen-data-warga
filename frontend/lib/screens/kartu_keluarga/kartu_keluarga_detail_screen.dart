import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/kartu_keluarga_model.dart';
import '../../models/warga_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/warga_avatar.dart';
import '../warga/warga_detail_screen.dart';
import 'kartu_keluarga_form_screen.dart';

class KartuKeluargaDetailScreen extends StatefulWidget {
  const KartuKeluargaDetailScreen({
    super.key,
    required this.kartuKeluargaId,
    this.initialSummary,
  });

  final int kartuKeluargaId;
  final KartuKeluargaModel? initialSummary;

  @override
  State<KartuKeluargaDetailScreen> createState() =>
      _KartuKeluargaDetailScreenState();
}

class _KartuKeluargaDetailScreenState extends State<KartuKeluargaDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<KartuKeluargaProvider>()
          .fetchDetail(widget.kartuKeluargaId);
    });
  }

  Future<void> _openEdit(KartuKeluargaModel kk) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KartuKeluargaEditScreen(kartuKeluarga: kk),
      ),
    );
    if (updated == true && mounted) {
      await context
          .read<KartuKeluargaProvider>()
          .fetchDetail(widget.kartuKeluargaId);
    }
  }

  Future<void> _handleDelete(KartuKeluargaModel kk) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Kartu Keluarga',
      message:
          'Apakah Anda yakin ingin menghapus Kartu Keluarga ${kk.nomorKk} atas nama ${kk.namaKepalaKeluarga}?',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );

    if (!confirmed || !mounted) return;

    final kkProvider = context.read<KartuKeluargaProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final wargaProvider = context.read<WargaProvider>();
    final result = await kkProvider.delete(kk.id);

    if (!mounted) return;

    if (result.success) {
      dashboardProvider.fetchSummary(silent: true);
      wargaProvider.fetchList(refresh: true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.message ?? 'Data Kartu Keluarga berhasil dihapus.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Penghapusan Ditolak'),
          content: Text(
            result.message ?? 'Kartu Keluarga tidak dapat dihapus.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 42),
              ),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _openWargaDetail(WargaModel warga) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WargaDetailScreen(
          wargaId: warga.id,
          initialSummary: warga,
        ),
      ),
    );
    if (mounted) {
      await context
          .read<KartuKeluargaProvider>()
          .fetchDetail(widget.kartuKeluargaId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KartuKeluargaProvider>();
    final isAdmin = context.select<AuthProvider, bool>((auth) => auth.isAdmin);
    final detail = provider.selectedDetail?.id == widget.kartuKeluargaId
        ? provider.selectedDetail
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kartu Keluarga'),
        actions: [
          if (detail != null) ...[
            IconButton(
              onPressed: provider.isSubmitting ? null : () => _openEdit(detail),
              tooltip: 'Edit Kartu Keluarga',
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
            if (isAdmin)
              IconButton(
                onPressed:
                    provider.isSubmitting ? null : () => _handleDelete(detail),
                tooltip: 'Hapus Kartu Keluarga',
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.danger,
                ),
              ),
          ],
        ],
      ),
      body: _buildBody(provider, detail),
    );
  }

  Widget _buildBody(
    KartuKeluargaProvider provider,
    KartuKeluargaModel? detail,
  ) {
    if (provider.isLoadingDetail && detail == null) {
      return const AppLoadingView(message: 'Memuat detail Kartu Keluarga...');
    }

    if (provider.detailErrorMessage != null && detail == null) {
      return AppErrorView(
        message: provider.detailErrorMessage!,
        onRetry: () => context
            .read<KartuKeluargaProvider>()
            .fetchDetail(widget.kartuKeluargaId),
      );
    }

    if (detail == null) {
      return AppEmptyView(
        icon: Icons.home_work_outlined,
        title: 'Data Tidak Ditemukan',
        description: 'Detail Kartu Keluarga tidak tersedia.',
        actionLabel: 'Muat Ulang',
        onAction: () => context
            .read<KartuKeluargaProvider>()
            .fetchDetail(widget.kartuKeluargaId),
      );
    }

    final theme = Theme.of(context);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<KartuKeluargaProvider>()
          .fetchDetail(widget.kartuKeluargaId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NOMOR KARTU KELUARGA',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detail.nomorKk,
                            style: AppTheme.tabularStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge.memberCount(detail.jumlahAnggota),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 14),
                _DetailRow(
                  label: 'Nama Kepala Keluarga',
                  value: detail.namaKepalaKeluarga,
                  isBold: true,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  label: 'Alamat Lengkap',
                  value: detail.alamat,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailRow(
                        label: 'RT / RW',
                        value: detail.rtRwFormatted,
                        tabular: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailRow(
                        label: 'Kode Pos',
                        value: (detail.kodePos != null &&
                                detail.kodePos!.trim().isNotEmpty)
                            ? detail.kodePos!.trim()
                            : '-',
                        tabular: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailRow(
                        label: 'Kelurahan',
                        value: detail.kelurahan,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailRow(
                        label: 'Kecamatan',
                        value: detail.kecamatan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailRow(
                        label: 'Kota / Kabupaten',
                        value: detail.kotaKabupaten,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailRow(
                        label: 'Provinsi',
                        value: detail.provinsi,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Anggota Keluarga Terdaftar',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Daftar warga yang terhubung dengan Kartu Keluarga ini.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '${detail.wargas.length} orang',
                style: AppTheme.tabularStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (detail.wargas.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              child: Column(
                children: [
                  const Icon(
                    Icons.person_off_outlined,
                    size: 28,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Belum Ada Anggota Keluarga',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kartu Keluarga ini belum memiliki data warga terdaftar.',
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...detail.wargas.map(
              (warga) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _MemberCard(
                  warga: warga,
                  onTap: () => _openWargaDetail(warga),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.tabular = false,
  });

  final String label;
  final String value;
  final bool isBold;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: tabular
              ? AppTheme.tabularStyle(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textPrimary,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.warga,
    required this.onTap,
  });

  final WargaModel warga;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WargaAvatar(
                name: warga.namaLengkap,
                imageUrl: warga.fotoProfilUrl,
                size: 40,
                borderRadius: 9,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      warga.namaLengkap,
                      style: theme.textTheme.titleSmall?.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'NIK: ${warga.nik}',
                      style: AppTheme.tabularStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.wargaStatus(warga.statusWarga),
              const SizedBox(width: 4),
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              StatusBadge(
                label: warga.hubunganKeluarga,
                backgroundColor: AppColors.neutralSoft,
                textColor: AppColors.textPrimary,
              ),
              StatusBadge.gender(warga.jenisKelamin),
              if (warga.pekerjaan.isNotEmpty)
                StatusBadge(
                  label: warga.pekerjaan,
                  backgroundColor: AppColors.canvas,
                  textColor: AppColors.textSecondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
