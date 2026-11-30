import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/network/api_exception.dart';
import '../models/kartu_keluarga_model.dart';
import '../models/pagination_meta_model.dart';
import '../services/kartu_keluarga_service.dart';

class KartuKeluargaActionResult {
  const KartuKeluargaActionResult({
    required this.success,
    this.message,
    this.data,
    this.fieldErrors = const {},
    this.statusCode,
  });

  final bool success;
  final String? message;
  final KartuKeluargaModel? data;
  final Map<String, List<String>> fieldErrors;
  final int? statusCode;
}

class KartuKeluargaProvider extends ChangeNotifier {
  KartuKeluargaProvider(this._service);

  final KartuKeluargaService _service;

  List<KartuKeluargaModel> _items = [];
  PaginationMetaModel? _meta;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  KartuKeluargaModel? _selectedDetail;
  bool _isLoadingDetail = false;
  String? _detailErrorMessage;

  bool _isSubmitting = false;

  List<KartuKeluargaModel> get items => _items;
  PaginationMetaModel? get meta => _meta;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _meta?.hasMore ?? false;
  int get totalCount => _meta?.total ?? _items.length;
  String? get errorMessage => _errorMessage;

  KartuKeluargaModel? get selectedDetail => _selectedDetail;
  bool get isLoadingDetail => _isLoadingDetail;
  String? get detailErrorMessage => _detailErrorMessage;

  bool get isSubmitting => _isSubmitting;

  Future<void> fetchList({
    String? search,
    bool refresh = false,
  }) async {
    if (search != null) {
      _searchQuery = search.trim();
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
        page: 1,
        perPage: AppConstants.defaultPerPage,
      );
      _items = result.items;
      _meta = result.meta;
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar Kartu Keluarga.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = (_meta?.currentPage ?? 1) + 1;
      final result = await _service.getList(
        search: _searchQuery,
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
      _detailErrorMessage = 'Gagal memuat detail Kartu Keluarga.';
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
      // Keep current detail if silent refresh fails.
    }
  }

  Future<List<KartuKeluargaModel>> fetchAllOptions({String search = ''}) async {
    return _service.getAll(search: search);
  }

  Future<KartuKeluargaActionResult> create(KartuKeluargaPayload payload) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final created = await _service.create(payload);
      await fetchList(refresh: true);
      return KartuKeluargaActionResult(
        success: true,
        message: 'Data Kartu Keluarga berhasil ditambahkan.',
        data: created,
      );
    } on ApiException catch (e) {
      return KartuKeluargaActionResult(
        success: false,
        message: e.message,
        fieldErrors: e.fieldErrors,
        statusCode: e.statusCode,
      );
    } catch (_) {
      return const KartuKeluargaActionResult(
        success: false,
        message: 'Gagal menyimpan data Kartu Keluarga.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<KartuKeluargaActionResult> update(
    int id,
    KartuKeluargaPayload payload,
  ) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final updated = await _service.update(id, payload);
      if (_selectedDetail?.id == id) {
        await fetchDetail(id);
      }
      await fetchList(refresh: true);
      return KartuKeluargaActionResult(
        success: true,
        message: 'Data Kartu Keluarga berhasil diperbarui.',
        data: updated,
      );
    } on ApiException catch (e) {
      return KartuKeluargaActionResult(
        success: false,
        message: e.message,
        fieldErrors: e.fieldErrors,
        statusCode: e.statusCode,
      );
    } catch (_) {
      return const KartuKeluargaActionResult(
        success: false,
        message: 'Gagal memperbarui data Kartu Keluarga.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<KartuKeluargaActionResult> delete(int id) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final message = await _service.delete(id);
      _items.removeWhere((item) => item.id == id);
      if (_selectedDetail?.id == id) {
        _selectedDetail = null;
      }
      await fetchList(refresh: true);
      return KartuKeluargaActionResult(
        success: true,
        message: message,
      );
    } on ApiException catch (e) {
      return KartuKeluargaActionResult(
        success: false,
        message: e.message,
        statusCode: e.statusCode,
      );
    } catch (_) {
      return const KartuKeluargaActionResult(
        success: false,
        message: 'Gagal menghapus data Kartu Keluarga.',
      );
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void reset() {
    _items = [];
    _meta = null;
    _searchQuery = '';
    _isLoading = false;
    _isLoadingMore = false;
    _errorMessage = null;
    _selectedDetail = null;
    _isLoadingDetail = false;
    _detailErrorMessage = null;
    _isSubmitting = false;
    notifyListeners();
  }
}
