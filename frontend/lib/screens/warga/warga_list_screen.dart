import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/warga_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/kartu_keluarga_picker_modal.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/warga_avatar.dart';
import 'warga_detail_screen.dart';
import 'warga_form_screen.dart';

class WargaListScreen extends StatefulWidget {
  const WargaListScreen({super.key});

  @override
  State<WargaListScreen> createState() => _WargaListScreenState();
}

class _WargaListScreenState extends State<WargaListScreen> {
  static const List<String> _genderOptions = ['Laki-laki', 'Perempuan'];
  static const List<String> _statusOptions = ['Aktif', 'Pindah', 'Meninggal'];

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;
  bool _isLoadingKkFilter = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 160) {
      context.read<WargaProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<WargaProvider>().fetchList(search: value);
    });
    setState(() {});
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<WargaProvider>().fetchList(search: '');
  }

  Future<void> _resetFilters({bool includeSearch = false}) async {
    if (includeSearch) {
      _debounce?.cancel();
      _searchController.clear();
      setState(() {});
    }
    await context.read<WargaProvider>().resetFilters(
          clearSearch: includeSearch,
        );
  }

  Future<void> _pickGenderFilter() async {
    final provider = context.read<WargaProvider>();
    final selected = await _showSimpleOptionSheet(
      title: 'Filter Jenis Kelamin',
      options: _genderOptions,
      currentValue: provider.selectedJenisKelamin,
      allLabel: 'Semua Jenis Kelamin',
    );
    if (selected == null || !mounted) return;
    if (selected.isEmpty) {
      await provider.fetchList(clearJenisKelamin: true);
    } else {
      await provider.fetchList(jenisKelamin: selected);
    }
  }

  Future<void> _pickStatusFilter() async {
    final provider = context.read<WargaProvider>();
    final selected = await _showSimpleOptionSheet(
      title: 'Filter Status Warga',
      options: _statusOptions,
      currentValue: provider.selectedStatusWarga,
      allLabel: 'Semua Status',
    );
    if (selected == null || !mounted) return;
    if (selected.isEmpty) {
      await provider.fetchList(clearStatusWarga: true);
    } else {
      await provider.fetchList(statusWarga: selected);
    }
  }

  Future<void> _pickKartuKeluargaFilter() async {
    if (_isLoadingKkFilter) return;

    setState(() => _isLoadingKkFilter = true);
    try {
      final kkProvider = context.read<KartuKeluargaProvider>();
      final wargaProvider = context.read<WargaProvider>();
      final options = await kkProvider.fetchAllOptions();

      if (!mounted) return;
      setState(() => _isLoadingKkFilter = false);

      if (options.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Belum ada data Kartu Keluarga terdaftar.'),
          ),
        );
        return;
      }

      final result = await showKartuKeluargaPickerModal(
        context: context,
        options: options,
        selectedId: wargaProvider.selectedKartuKeluargaId,
        title: 'Filter Berdasarkan Nomor KK',
        allowClear: true,
      );

      if (result == null || !mounted) return;
      if (result.cleared) {
        await wargaProvider.fetchList(clearKartuKeluarga: true);
      } else if (result.selected != null) {
        await wargaProvider.fetchList(kartuKeluarga: result.selected);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingKkFilter = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(e.message),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingKkFilter = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.danger,
          content: Text('Gagal memuat daftar Kartu Keluarga.'),
        ),
      );
    }
  }

  Future<String?> _showSimpleOptionSheet({
    required String title,
    required List<String> options,
    required String? currentValue,
    required String allLabel,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    return showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _SimpleOptionSheet(
        title: title,
        options: options,
        currentValue: currentValue,
        allLabel: allLabel,
      ),
    );
  }

  Future<void> _handleExportPdf() async {
    final wargaProvider = context.read<WargaProvider>();
    if (wargaProvider.isExportingPdf) return;
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      final bytes = await wargaProvider.exportPdf();
      if (!mounted) return;

      final timestamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
      final filename = 'laporan-data-warga-$timestamp.pdf';
      final filterSummary = wargaProvider.activeFilterSummary;

      final action = await _showPdfExportSheet(
        filename: filename,
        filterSummary: filterSummary,
      );

      if (!mounted || action == null) return;

      if (action == _PdfExportAction.preview) {
        try {
          await Printing.layoutPdf(
            name: filename,
            onLayout: (_) async => bytes,
          );
        } catch (_) {
          if (!mounted) return;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(
              backgroundColor: AppColors.danger,
              content: Text('Gagal membuka pratinjau PDF.'),
            ),
          );
        }
      } else if (action == _PdfExportAction.share) {
        try {
          await Printing.sharePdf(
            bytes: bytes,
            filename: filename,
          );
        } catch (_) {
          if (!mounted) return;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(
              backgroundColor: AppColors.danger,
              content: Text('Gagal membagikan file PDF.'),
            ),
          );
        }
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(e.message),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.danger,
          content: Text('Gagal mengunduh laporan PDF data warga.'),
        ),
      );
    }
  }

  Future<_PdfExportAction?> _showPdfExportSheet({
    required String filename,
    required String filterSummary,
  }) {
    FocusManager.instance.primaryFocus?.unfocus();
    return showModalBottomSheet<_PdfExportAction>(
      context: context,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _PdfExportSheet(
        filename: filename,
        filterSummary: filterSummary,
      ),
    );
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const WargaCreateScreen(),
      ),
    );
  }

  Future<void> _openDetail(WargaModel warga) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WargaDetailScreen(
          wargaId: warga.id,
          initialSummary: warga,
        ),
      ),
    );
  }

  Future<void> _openEdit(WargaModel warga) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => WargaEditScreen(warga: warga),
      ),
    );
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
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(result.message ?? 'Gagal menghapus data warga.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WargaProvider>();
    final isAdmin = context.select<AuthProvider, bool>((auth) => auth.isAdmin);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari NIK atau Nama Lengkap Warga...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: _clearSearch,
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close, size: 18),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: provider.selectedJenisKelamin ?? 'Jenis Kelamin',
                        icon: Icons.wc_outlined,
                        isActive: provider.selectedJenisKelamin != null,
                        onTap: _pickGenderFilter,
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: provider.selectedStatusWarga ?? 'Status Warga',
                        icon: Icons.flag_outlined,
                        isActive: provider.selectedStatusWarga != null,
                        onTap: _pickStatusFilter,
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: provider.selectedKartuKeluarga != null
                            ? 'KK: ${provider.selectedKartuKeluarga!.nomorKk}'
                            : 'Nomor KK',
                        icon: Icons.home_work_outlined,
                        isActive: provider.selectedKartuKeluarga != null,
                        isLoading: _isLoadingKkFilter,
                        onTap: _pickKartuKeluargaFilter,
                      ),
                      if (provider.hasActiveFilters) ...[
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => _resetFilters(includeSearch: false),
                          icon: const Icon(Icons.restart_alt, size: 16),
                          label: const Text('Reset Filter'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            minimumSize: const Size(0, 34),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        provider.meta != null && !provider.isLoading
                            ? 'Menampilkan ${AppFormatters.number(provider.items.length)} dari ${AppFormatters.number(provider.totalCount)} Warga'
                            : 'Daftar Data Warga',
                        style: AppTheme.tabularStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed:
                          provider.isExportingPdf ? null : _handleExportPdf,
                      icon: provider.isExportingPdf
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                          : const Icon(
                              Icons.picture_as_pdf_outlined,
                              size: 16,
                              color: AppColors.primary,
                            ),
                      label: Text(
                        provider.isExportingPdf ? 'Mengunduh...' : 'Export PDF',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primarySoft),
                        backgroundColor: AppColors.primaryMuted,
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _buildListBody(provider, isAdmin),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.person_add_alt_1_outlined, size: 20),
        label: const Text('Tambah Warga'),
      ),
    );
  }

  Widget _buildListBody(WargaProvider provider, bool isAdmin) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const AppLoadingView(message: 'Memuat daftar Data Warga...');
    }

    if (provider.errorMessage != null && provider.items.isEmpty) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: () => context.read<WargaProvider>().fetchList(),
      );
    }

    if (provider.items.isEmpty) {
      final hasQueryOrFilter = provider.hasAnyQueryOrFilter;
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () =>
            context.read<WargaProvider>().fetchList(refresh: true),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: AppEmptyView(
                  icon: hasQueryOrFilter
                      ? Icons.filter_alt_off_outlined
                      : Icons.people_outline,
                  title: hasQueryOrFilter
                      ? 'Data Warga Tidak Ditemukan'
                      : 'Belum Ada Data Warga',
                  description: hasQueryOrFilter
                      ? 'Tidak ada data warga yang cocok dengan pencarian atau filter aktif (${provider.activeFilterSummary}).'
                      : 'Tambahkan data warga baru yang terhubung dengan Kartu Keluarga terdaftar.',
                  actionLabel:
                      hasQueryOrFilter ? 'Reset Filter & Pencarian' : 'Tambah Warga',
                  onAction: hasQueryOrFilter
                      ? () => _resetFilters(includeSearch: true)
                      : _openCreate,
                ),
              ),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<WargaProvider>().fetchList(refresh: true),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
        itemCount: provider.items.length + (provider.hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= provider.items.length) {
            return _LoadMoreFooter(
              isLoadingMore: provider.isLoadingMore,
              onLoadMore: () => context.read<WargaProvider>().loadMore(),
            );
          }

          final warga = provider.items[index];
          return _WargaCard(
            warga: warga,
            canDelete: isAdmin,
            onTap: () => _openDetail(warga),
            onEdit: () => _openEdit(warga),
            onDelete: () => _handleDelete(warga),
          );
        },
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final bool isActive;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.primaryMuted : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isActive ? AppColors.primary : AppColors.border,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                Icon(
                  icon,
                  size: 15,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTheme.tabularStyle(
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetOptionTile extends StatelessWidget {
  const _SheetOptionTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      backgroundColor: isSelected ? AppColors.primaryMuted : AppColors.surface,
      borderColor: isSelected ? AppColors.primary : AppColors.border,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
          if (isSelected)
            const Icon(
              Icons.check_circle,
              size: 18,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }
}

class _WargaCard extends StatelessWidget {
  const _WargaCard({
    required this.warga,
    required this.canDelete,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final WargaModel warga;
  final bool canDelete;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final kk = warga.kartuKeluarga;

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
                size: 46,
                borderRadius: 10,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      warga.nik,
                      style: AppTheme.tabularStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      warga.namaLengkap,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusBadge.wargaStatus(warga.statusWarga),
                        StatusBadge.gender(warga.jenisKelamin),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (kk != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.home_work_outlined,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'KK ${kk.nomorKk} • ${kk.namaKepalaKeluarga}',
                          style: AppTheme.tabularStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${kk.alamat} • ${kk.rtRwFormatted}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              TextButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('Detail'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 34),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              if (canDelete) ...[
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Hapus'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 34),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({
    required this.isLoadingMore,
    required this.onLoadMore,
  });

  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Center(
        child: OutlinedButton(
          onPressed: onLoadMore,
          child: const Text('Muat Lebih Banyak'),
        ),
      ),
    );
  }
}

enum _PdfExportAction {
  preview,
  share,
}

class _SimpleOptionSheet extends StatefulWidget {
  const _SimpleOptionSheet({
    required this.title,
    required this.options,
    required this.currentValue,
    required this.allLabel,
  });

  final String title;
  final List<String> options;
  final String? currentValue;
  final String allLabel;

  @override
  State<_SimpleOptionSheet> createState() => _SimpleOptionSheetState();
}

class _SimpleOptionSheetState extends State<_SimpleOptionSheet> {
  bool _isClosing = false;

  void _select(String value) {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(widget.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            _SheetOptionTile(
              label: widget.allLabel,
              isSelected:
                  widget.currentValue == null || widget.currentValue!.isEmpty,
              onTap: () => _select(''),
            ),
            const SizedBox(height: 6),
            ...widget.options.map(
              (opt) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _SheetOptionTile(
                  label: opt,
                  isSelected: widget.currentValue == opt,
                  onTap: () => _select(opt),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfExportSheet extends StatefulWidget {
  const _PdfExportSheet({
    required this.filename,
    required this.filterSummary,
  });

  final String filename;
  final String filterSummary;

  @override
  State<_PdfExportSheet> createState() => _PdfExportSheetState();
}

class _PdfExportSheetState extends State<_PdfExportSheet> {
  bool _isClosing = false;

  void _selectAction(_PdfExportAction action) {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryMuted,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.primarySoft),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Laporan PDF Siap',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.filename,
                        style: AppTheme.tabularStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.canvas,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                'Cakupan Filter: ${widget.filterSummary}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _selectAction(_PdfExportAction.preview),
                icon: const Icon(Icons.preview_outlined, size: 18),
                label: const Text('Pratinjau & Simpan PDF'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _selectAction(_PdfExportAction.share),
                icon: const Icon(Icons.share_outlined, size: 18),
                label: const Text('Bagikan File PDF'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
