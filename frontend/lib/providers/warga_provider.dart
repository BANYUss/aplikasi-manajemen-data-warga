import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/network/api_exception.dart';
import '../models/kartu_keluarga_model.dart';
import '../models/pagination_meta_model.dart';
import '../models/warga_model.dart';
import '../services/warga_service.dart';

class WargaActionResult {
  const WargaActionResult({
    required this.success,
    this.message,
    this.data,
    this.fieldErrors = const {},
    this.statusCode,
  });

  final bool success;
  final String? message;
  final WargaModel? data;
  final Map<String, List<String>> fieldErrors;
  final int? statusCode;
}

class WargaProvider extends ChangeNotifier {
  WargaProvider(this._service);

  final WargaService _service;

  List<WargaModel> _items = [];
  PaginationMetaModel? _meta;
  String _searchQuery = '';
  String? _selectedJenisKelamin;
  String? _selectedStatusWarga;
  KartuKeluargaModel? _selectedKartuKeluarga;

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  WargaModel? _selectedDetail;
  bool _isLoadingDetail = false;
  String? _detailErrorMessage;

  bool _isSubmitting = false;
  bool _isExportingPdf = false;

  List<WargaModel> get items => _items;
  PaginationMetaModel? get meta => _meta;
  String get searchQuery => _searchQuery;
  String? get selectedJenisKelamin => _selectedJenisKelamin;
  String? get selectedStatusWarga => _selectedStatusWarga;
  KartuKeluargaModel? get selectedKartuKeluarga => _selectedKartuKeluarga;
  int? get selectedKartuKeluargaId => _selectedKartuKeluarga?.id;

  bool get hasActiveFilters =>
      (_selectedJenisKelamin != null && _selectedJenisKelamin!.isNotEmpty) ||
      (_selectedStatusWarga != null && _selectedStatusWarga!.isNotEmpty) ||
      _selectedKartuKeluarga != null;

  bool get hasAnyQueryOrFilter =>
      _searchQuery.isNotEmpty || hasActiveFilters;

  int get activeFilterCount {
    var count = 0;
    if (_selectedJenisKelamin != null && _selectedJenisKelamin!.isNotEmpty) {
      count++;
    }
    if (_selectedStatusWarga != null && _selectedStatusWarga!.isNotEmpty) {
      count++;
    }
    if (_selectedKartuKeluarga != null) {
      count++;
    }
    return count;
  }

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _meta?.hasMore ?? false;
  int get totalCount => _meta?.total ?? _items.length;
  String? get errorMessage => _errorMessage;

  WargaModel? get selectedDetail => _selectedDetail;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailErrorMessage => _detailErrorMessage;

  bool get isSubmitting => _isSubmitting;
  bool get isExportingPdf => _isExportingPdf;

  String get activeFilterSummary {
    final parts = <String>[];
    if (_searchQuery.isNotEmpty) {
      parts.add('Cari: "$_searchQuery"');
    }
    if (_selectedJenisKelamin != null && _selectedJenisKelamin!.isNotEmpty) {
      parts.add(_selectedJenisKelamin!);
    }
    if (_selectedStatusWarga != null && _selectedStatusWarga!.isNotEmpty) {
      parts.add('Status: $_selectedStatusWarga');
    }
    if (_selectedKartuKeluarga != null) {
      parts.add('KK: ${_selectedKartuKeluarga!.nomorKk}');
    }
    return parts.isEmpty ? 'Semua Data Warga' : parts.join(' • ');
  }

  Future<void> fetchList({
    String? search,
    String? jenisKelamin,
    bool clearJenisKelamin = false,
    String? statusWarga,
    bool clearStatusWarga = false,
    KartuKeluargaModel? kartuKeluarga,
    bool clearKartuKeluarga = false,
    bool refresh = false,
  }) async {
    if (search != null) {
      _searchQuery = search.trim();
    }
    if (clearJenisKelamin) {
      _selectedJenisKelamin = null;
    } else if (jenisKelamin != null) {
      _selectedJenisKelamin =
          jenisKelamin.trim().isEmpty ? null : jenisKelamin.trim();
    }
    if (clearStatusWarga) {
      _selectedStatusWarga = null;
    } else if (statusWarga != null) {
      _selectedStatusWarga =
          statusWarga.trim().isEmpty ? null : statusWarga.trim();
    }
    if (clearKartuKeluarga) {
      _selectedKartuKeluarga = null;
    } else if (kartuKeluarga != null) {
      _selectedKartuKeluarga = kartuKeluarga;
    }

    if (!refresh) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    } else {
      _errorMessage = null;
    }

    try {
      final result = await _service.getList(
        search: _searchQuery,
        jenisKelamin: _selectedJenisKelamin,
        statusWarga: _selectedStatusWarga,
        kartuKeluargaId: _selectedKartuKeluarga?.id,
        page: 1,
        perPage: AppConstants.defaultPerPage,
      );
      _items = result.items;
      _meta = result.meta;
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar Data Warga.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetFilters({bool clearSearch = false}) async {
    _selectedJenisKelamin = null;
    _selectedStatusWarga = null;
    _selectedKartuKeluarga = null;
    if (clearSearch) {
      _searchQuery = '';
    }
    await fetchList();
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = (_meta?.currentPage ?? 1) + 1;
      final result = await _service.getList(
        search: _searchQuery,
        jenisKelamin: _selectedJenisKelamin,
        statusWarga: _selectedStatusWarga,
        kartuKeluargaId: _selectedKartuKeluarga?.id,
        page: nextPage,
        perPage: AppConstants.defaultPerPage,
      );
      _items = [..._items, ...result.items];
      _meta = result.meta;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat halaman berikutnya.';
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchDetail(int id) async {
    _isLoadingDetail = true;
    _detailErrorMessage = null;
    notifyListeners();

    try {
      _selectedDetail = await _service.getDetail(id);
      _detailErrorMessage = null;
    } on ApiException catch (e) {
      _detailErrorMessage = e.message;
    } catch (_) {
      _detailErrorMessage = 'Gagal memuat detail Data Warga.';
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> refreshSelectedDetailIfLoaded() async {
    final currentId = _selectedDetail?.id;
    if (currentId == null) return;
    try {
      _selectedDetail = await _service.getDetail(currentId);
      _detailErrorMessage = null;
      notifyListeners();
    } catch (_) {
      // Ignore silent refresh failure.
    }
  }

  Future<WargaActionResult> create(WargaPayload payload) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final created = await _service.create(payload);

      try {
        await fetchList(refresh: true);
      } catch (refreshError) {
        if (kDebugMode) {
          debugPrint('Gagal menyegarkan daftar warga pasca create: $refreshError');
        }
      }

      return WargaActionResult(
        success: true,
        message: 'Data warga berhasil ditambahkan.',
        data: created,
      );
    } on ApiException catch (e) {
      return WargaActionResult(
        success: false,
        message: e.message,
        fieldErrors: e.fieldErrors,
        statusCode: e.statusCode,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error tidak terduga saat create warga: $e');
      }
      return const WargaActionResult(
        success: false,
        message: 'Gagal menyimpan data warga.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<WargaActionResult> update(int id, WargaPayload payload) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final updated = await _service.update(id, payload);
      if (_selectedDetail?.id == id) {
        _selectedDetail = updated;
      }

      try {
        await fetchList(refresh: true);
      } catch (refreshError) {
        if (kDebugMode) {
          debugPrint('Gagal menyegarkan daftar warga pasca update: $refreshError');
        }
      }

      return WargaActionResult(
        success: true,
        message: 'Data warga berhasil diperbarui.',
        data: updated,
      );
    } on ApiException catch (e) {
      return WargaActionResult(
        success: false,
        message: e.message,
        fieldErrors: e.fieldErrors,
        statusCode: e.statusCode,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error tidak terduga saat update warga: $e');
      }
      return const WargaActionResult(
        success: false,
        message: 'Gagal memperbarui data warga.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<WargaActionResult> delete(int id) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final message = await _service.delete(id);
      _items.removeWhere((item) => item.id == id);
      if (_selectedDetail?.id == id) {
        _selectedDetail = null;
      }

      try {
        await fetchList(refresh: true);
      } catch (refreshError) {
        if (kDebugMode) {
          debugPrint('Gagal menyegarkan daftar warga pasca delete: $refreshError');
        }
      }

      return WargaActionResult(
        success: true,
        message: message,
      );
    } on ApiException catch (e) {
      return WargaActionResult(
        success: false,
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error tidak terduga saat delete warga: $e');
      }
      return const WargaActionResult(
        success: false,
        message: 'Gagal menghapus data warga.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<Uint8List> exportPdf() async {
    _isExportingPdf = true;
    notifyListeners();

    try {
      return await _service.exportPdf(
        search: _searchQuery,
        jenisKelamin: _selectedJenisKelamin,
        statusWarga: _selectedStatusWarga,
        kartuKeluargaId: _selectedKartuKeluarga?.id,
      );
    } finally {
      _isExportingPdf = false;
      notifyListeners();
    }
  }

  void reset() {
    _items = [];
    _meta = null;
    _searchQuery = '';
    _selectedJenisKelamin = null;
    _selectedStatusWarga = null;
    _selectedKartuKeluarga = null;
    _isLoading = false;
    _isLoadingMore = false;
    _errorMessage = null;
    _selectedDetail = null;
    _isLoadingDetail = false;
    _detailErrorMessage = null;
    _isSubmitting = false;
    _isExportingPdf = false;
    notifyListeners();
  }
}
