import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../models/warga_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/kartu_keluarga_preview_card.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/warga_avatar.dart';
import '../kartu_keluarga/kartu_keluarga_detail_screen.dart';
import 'warga_form_screen.dart';

class WargaDetailScreen extends StatefulWidget {
  const WargaDetailScreen({
    super.key,
    required this.wargaId,
    this.initialSummary,
  });

  final int wargaId;
  final WargaModel? initialSummary;

  @override
  State<WargaDetailScreen> createState() => _WargaDetailScreenState();
}

class _WargaDetailScreenState extends State<WargaDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<WargaProvider>().fetchDetail(widget.wargaId);
    });
  }

  Future<void> _openEdit(WargaModel warga) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WargaEditScreen(warga: warga),
      ),
    );
    if (updated == true && mounted) {
      await context.read<WargaProvider>().fetchDetail(widget.wargaId);
    }
  }

  Future<void> _handleDelete(WargaModel warga) async {
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus Data Warga',
      message:
          'Apakah Anda yakin ingin menghapus data warga ${warga.namaLengkap} (NIK: ${warga.nik})?',
      confirmLabel: 'Hapus',
      isDestructive: true,
    );

    if (!confirmed || !mounted) return;

    final wargaProvider = context.read<WargaProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    final kkProvider = context.read<KartuKeluargaProvider>();

    final result = await wargaProvider.delete(warga.id);
    if (!mounted) return;

    if (result.success) {
      dashboardProvider.fetchSummary(silent: true);
      kkProvider.fetchList(refresh: true);
      kkProvider.refreshSelectedDetailIfLoaded();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message ?? 'Data warga berhasil dihapus.'),
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(result.message ?? 'Gagal menghapus data warga.'),
        ),
      );
    }
  }

  Future<void> _openKartuKeluargaDetail(WargaModel warga) async {
    final kk = warga.kartuKeluarga;
    if (kk == null) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KartuKeluargaDetailScreen(
          kartuKeluargaId: kk.id,
          initialSummary: kk,
        ),
      ),
    );
    if (mounted) {
      await context.read<WargaProvider>().fetchDetail(widget.wargaId);
    }
  }

  Future<void> _openPhotoPreview(WargaModel warga) async {
    final photoUrl = warga.fotoProfilUrl?.trim();
    if (photoUrl == null || photoUrl.isEmpty) return;

    FocusManager.instance.primaryFocus?.unfocus();
    await showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (_) => _PhotoPreviewDialog(
        imageUrl: photoUrl,
        title: warga.namaLengkap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WargaProvider>();
    final isAdmin = context.select<AuthProvider, bool>((auth) => auth.isAdmin);
    final detail = provider.selectedDetail?.id == widget.wargaId
        ? provider.selectedDetail
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Warga'),
        actions: [
          if (detail != null) ...[
            IconButton(
              onPressed: provider.isSubmitting ? null : () => _openEdit(detail),
              tooltip: 'Edit Warga',
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
            if (isAdmin)
              IconButton(
                onPressed:
                    provider.isSubmitting ? null : () => _handleDelete(detail),
                tooltip: 'Hapus Warga',
                icon: const Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: AppColors.danger,
                ),
              ),
          ],
        ],
      ),
      body: SafeArea(
        top: false,
        child: _buildBody(provider, detail),
      ),
    );
  }

  Widget _buildBody(WargaProvider provider, WargaModel? detail) {
    if (provider.isLoadingDetail && detail == null) {
      return const AppLoadingView(message: 'Memuat detail Data Warga...');
    }

    if (provider.detailErrorMessage != null && detail == null) {
      return AppErrorView(
        message: provider.detailErrorMessage!,
        onRetry: () => context.read<WargaProvider>().fetchDetail(widget.wargaId),
      );
    }

    if (detail == null) {
      return AppEmptyView(
        icon: Icons.person_off_outlined,
        title: 'Data Tidak Ditemukan',
        description: 'Detail data warga tidak tersedia.',
        actionLabel: 'Muat Ulang',
        onAction: () =>
            context.read<WargaProvider>().fetchDetail(widget.wargaId),
      );
    }

    final theme = Theme.of(context);
    final kk = detail.kartuKeluarga;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () =>
          context.read<WargaProvider>().fetchDetail(widget.wargaId),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Profile Header Card
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: detail.hasFotoProfil
                          ? () => _openPhotoPreview(detail)
                          : null,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          WargaAvatar(
                            name: detail.namaLengkap,
                            imageUrl: detail.fotoProfilUrl,
                            size: 68,
                            borderRadius: 12,
                          ),
                          if (detail.hasFotoProfil)
                            Positioned(
                              right: -4,
                              bottom: -4,
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.surface,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.zoom_in,
                                  size: 13,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            detail.namaLengkap,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 17,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detail.nik,
                            style: AppTheme.tabularStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              StatusBadge.wargaStatus(detail.statusWarga),
                              StatusBadge.gender(detail.jenisKelamin),
                              StatusBadge(
                                label: detail.hubunganKeluarga,
                                backgroundColor: AppColors.neutralSoft,
                                textColor: AppColors.textPrimary,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Biodata & Kependudukan Card
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi Kependudukan',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 14),
                _DetailField(
                  label: 'Nomor Induk Kependudukan (NIK)',
                  value: detail.nik,
                  tabular: true,
                  isBold: true,
                ),
                const SizedBox(height: 12),
                _DetailField(
                  label: 'Nama Lengkap',
                  value: detail.namaLengkap,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailField(
                        label: 'Hubungan dalam Keluarga',
                        value: detail.hubunganKeluarga,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailField(
                        label: 'Jenis Kelamin',
                        value: detail.jenisKelamin,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _DetailField(
                  label: 'Tempat & Tanggal Lahir',
                  value: detail.ttlFormatted,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailField(
                        label: 'Agama',
                        value: detail.agama,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailField(
                        label: 'Status Perkawinan',
                        value: detail.statusPerkawinan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailField(
                        label: 'Pendidikan',
                        value: detail.pendidikan,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailField(
                        label: 'Pekerjaan',
                        value: detail.pekerjaan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _DetailField(
                        label: 'Nomor Telepon',
                        value: (detail.noTelepon != null &&
                                detail.noTelepon!.trim().isNotEmpty)
                            ? detail.noTelepon!.trim()
                            : '-',
                        tabular: true,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _DetailField(
                        label: 'Tanggal Masuk',
                        value: detail.tanggalMasukFormatted,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _DetailField(
                  label: 'Status Warga',
                  value: detail.statusWarga,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Kartu Info KK Terkait
          if (kk != null)
            KartuKeluargaPreviewCard(
              kartuKeluarga: kk,
              sectionLabel: 'KARTU KELUARGA TERKAIT',
              backgroundColor: AppColors.surface,
              borderColor: AppColors.border,
              onTap: () => _openKartuKeluargaDetail(detail),
            )
          else
            AppCard(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Informasi Kartu Keluarga terkait tidak tersedia.',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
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

class _PhotoPreviewDialog extends StatefulWidget {
  const _PhotoPreviewDialog({
    required this.imageUrl,
    required this.title,
  });

  final String imageUrl;
  final String title;

  @override
  State<_PhotoPreviewDialog> createState() => _PhotoPreviewDialogState();
}

class _PhotoPreviewDialogState extends State<_PhotoPreviewDialog> {
  bool _isClosing = false;

  void _close() {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: _close,
                    tooltip: 'Tutup',
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Image.network(
                      widget.imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        );
                      },
                      errorBuilder: (_, _, _) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.white70,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Gagal memuat foto profil.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
