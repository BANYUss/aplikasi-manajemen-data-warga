import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../models/kartu_keluarga_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../providers/kartu_keluarga_provider.dart';
import '../../providers/warga_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/state_views.dart';
import '../../widgets/status_badge.dart';
import 'kartu_keluarga_detail_screen.dart';
import 'kartu_keluarga_form_screen.dart';

class KartuKeluargaListScreen extends StatefulWidget {
  const KartuKeluargaListScreen({super.key});

  @override
  State<KartuKeluargaListScreen> createState() =>
      _KartuKeluargaListScreenState();
}

class _KartuKeluargaListScreenState extends State<KartuKeluargaListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _debounce;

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
      context.read<KartuKeluargaProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<KartuKeluargaProvider>().fetchList(search: value);
    });
    setState(() {});
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    context.read<KartuKeluargaProvider>().fetchList(search: '');
  }

  Future<void> _openCreate() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => const KartuKeluargaCreateScreen(),
      ),
    );
  }

  Future<void> _openDetail(KartuKeluargaModel kk) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KartuKeluargaDetailScreen(
          kartuKeluargaId: kk.id,
          initialSummary: kk,
        ),
      ),
    );
  }

  Future<void> _openEdit(KartuKeluargaModel kk) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => KartuKeluargaEditScreen(kartuKeluarga: kk),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KartuKeluargaProvider>();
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
                    hintText: 'Cari Nomor KK atau Nama Kepala Keluarga...',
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
                if (provider.meta != null && !provider.isLoading) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Menampilkan ${AppFormatters.number(provider.items.length)} dari ${AppFormatters.number(provider.totalCount)} Kartu Keluarga',
                    style: AppTheme.tabularStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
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
        icon: const Icon(Icons.add, size: 20),
        label: const Text('Tambah KK'),
      ),
    );
  }

  Widget _buildListBody(KartuKeluargaProvider provider, bool isAdmin) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const AppLoadingView(message: 'Memuat daftar Kartu Keluarga...');
    }

    if (provider.errorMessage != null && provider.items.isEmpty) {
      return AppErrorView(
        message: provider.errorMessage!,
        onRetry: () => context.read<KartuKeluargaProvider>().fetchList(),
      );
    }

    if (provider.items.isEmpty) {
      final hasSearch = provider.searchQuery.isNotEmpty;
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () =>
            context.read<KartuKeluargaProvider>().fetchList(refresh: true),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: AppEmptyView(
                  icon: hasSearch
                      ? Icons.search_off_outlined
                      : Icons.home_work_outlined,
                  title: hasSearch
                      ? 'Kartu Keluarga Tidak Ditemukan'
                      : 'Belum Ada Kartu Keluarga',
                  description: hasSearch
                      ? 'Tidak ada Kartu Keluarga yang cocok dengan kata kunci "${provider.searchQuery}".'
                      : 'Tambahkan data Kartu Keluarga pertama sebagai master data sebelum mendaftarkan warga.',
                  actionLabel: hasSearch ? 'Reset Pencarian' : 'Tambah KK',
                  onAction: hasSearch ? _clearSearch : _openCreate,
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
          context.read<KartuKeluargaProvider>().fetchList(refresh: true),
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
              onLoadMore: () =>
                  context.read<KartuKeluargaProvider>().loadMore(),
            );
          }

          final kk = provider.items[index];
          return _KartuKeluargaCard(
            kk: kk,
            canDelete: isAdmin,
            onTap: () => _openDetail(kk),
            onEdit: () => _openEdit(kk),
            onDelete: () => _handleDelete(kk),
          );
        },
      ),
    );
  }
}

class _KartuKeluargaCard extends StatelessWidget {
  const _KartuKeluargaCard({
    required this.kk,
    required this.canDelete,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final KartuKeluargaModel kk;
  final bool canDelete;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kk.nomorKk,
                      style: AppTheme.tabularStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kk.namaKepalaKeluarga,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.memberCount(kk.jumlahAnggota),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${kk.alamat} • ${kk.rtRwFormatted}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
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
