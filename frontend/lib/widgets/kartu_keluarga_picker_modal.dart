import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../models/kartu_keluarga_model.dart';
import 'app_card.dart';
import 'status_badge.dart';

class KartuKeluargaPickerResult {
  const KartuKeluargaPickerResult({
    required this.cleared,
    this.selected,
  });

  final bool cleared;
  final KartuKeluargaModel? selected;
}

Future<KartuKeluargaPickerResult?> showKartuKeluargaPickerModal({
  required BuildContext context,
  required List<KartuKeluargaModel> options,
  int? selectedId,
  String title = 'Pilih Kartu Keluarga',
  bool allowClear = false,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<KartuKeluargaPickerResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => _KartuKeluargaPickerSheet(
      options: options,
      selectedId: selectedId,
      title: title,
      allowClear: allowClear,
    ),
  );
}

class _KartuKeluargaPickerSheet extends StatefulWidget {
  const _KartuKeluargaPickerSheet({
    required this.options,
    required this.selectedId,
    required this.title,
    required this.allowClear,
  });

  final List<KartuKeluargaModel> options;
  final int? selectedId;
  final String title;
  final bool allowClear;

  @override
  State<_KartuKeluargaPickerSheet> createState() =>
      _KartuKeluargaPickerSheetState();
}

class _KartuKeluargaPickerSheetState extends State<_KartuKeluargaPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _isClosing = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _closeWithResult([KartuKeluargaPickerResult? result]) {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop(result);
  }

  List<KartuKeluargaModel> get _filteredOptions {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.options;
    return widget.options.where((kk) {
      return kk.nomorKk.toLowerCase().contains(q) ||
          kk.namaKepalaKeluarga.toLowerCase().contains(q) ||
          kk.alamat.toLowerCase().contains(q) ||
          kk.rtRwFormatted.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filteredOptions;
    final maxHeight = MediaQuery.of(context).size.height * 0.82;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SizedBox(
          height: maxHeight,
          child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Pilih dari ${widget.options.length} Kartu Keluarga terdaftar',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _closeWithResult(),
                  tooltip: 'Tutup',
                  icon: const Icon(Icons.close, size: 20),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _query = val),
              decoration: InputDecoration(
                hintText: 'Cari Nomor KK, Kepala Keluarga, atau Alamat...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close, size: 18),
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_outlined,
                            size: 32,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Kartu Keluarga Tidak Ditemukan',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tidak ada Kartu Keluarga yang cocok dengan kata kunci "$_query".',
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    itemCount: filtered.length + (widget.allowClear ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      if (widget.allowClear && index == 0) {
                        final isAllSelected = widget.selectedId == null;
                        return AppCard(
                          onTap: () => _closeWithResult(
                            const KartuKeluargaPickerResult(cleared: true),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          backgroundColor: isAllSelected
                              ? AppColors.primaryMuted
                              : AppColors.surface,
                          borderColor: isAllSelected
                              ? AppColors.primary
                              : AppColors.border,
                          child: Row(
                            children: [
                              Icon(
                                Icons.all_inclusive,
                                size: 18,
                                color: isAllSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Semua Kartu Keluarga',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: isAllSelected
                                        ? AppColors.primary
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (isAllSelected)
                                const Icon(
                                  Icons.check_circle,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                            ],
                          ),
                        );
                      }

                      final kk =
                          filtered[widget.allowClear ? index - 1 : index];
                      final isSelected = kk.id == widget.selectedId;

                      return AppCard(
                        onTap: () => _closeWithResult(
                          KartuKeluargaPickerResult(
                            cleared: false,
                            selected: kk,
                          ),
                        ),
                        padding: const EdgeInsets.all(12),
                        backgroundColor: isSelected
                            ? AppColors.primaryMuted
                            : AppColors.surface,
                        borderColor:
                            isSelected ? AppColors.primary : AppColors.border,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    kk.nomorKk,
                                    style: AppTheme.tabularStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                                StatusBadge.memberCount(kk.jumlahAnggota),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check_circle,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              kk.namaKepalaKeluarga,
                              style: theme.textTheme.titleSmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${kk.alamat} • ${kk.rtRwFormatted}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
        ),
      ),
    );
  }
}
