import 'dart:typed_data';

import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/utils/json_parsers.dart';
import '../models/pagination_meta_model.dart';
import '../models/warga_model.dart';

class PaginatedWargaResult {
  const PaginatedWargaResult({
    required this.items,
    required this.meta,
  });

  final List<WargaModel> items;
  final PaginationMetaModel meta;
}

class WargaService {
  WargaService(this._apiClient);

  final ApiClient _apiClient;

  Map<String, dynamic> _buildFilterParams({
    String search = '',
    String? jenisKelamin,
    String? statusWarga,
    int? kartuKeluargaId,
  }) {
    final params = <String, dynamic>{};
    if (search.trim().isNotEmpty) {
      params['search'] = search.trim();
    }
    if (jenisKelamin != null && jenisKelamin.trim().isNotEmpty) {
      params['jenis_kelamin'] = jenisKelamin.trim();
    }
    if (statusWarga != null && statusWarga.trim().isNotEmpty) {
      params['status_warga'] = statusWarga.trim();
    }
    if (kartuKeluargaId != null && kartuKeluargaId > 0) {
      params['kartu_keluarga_id'] = kartuKeluargaId;
    }
    return params;
  }

  Future<PaginatedWargaResult> getList({
    String search = '',
    String? jenisKelamin,
    String? statusWarga,
    int? kartuKeluargaId,
    int page = 1,
    int perPage = AppConstants.defaultPerPage,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      ..._buildFilterParams(
        search: search,
        jenisKelamin: jenisKelamin,
        statusWarga: statusWarga,
        kartuKeluargaId: kartuKeluargaId,
      ),
    };

    final response = await _apiClient.get(
      '/warga',
      queryParameters: queryParams,
    );

    final body = JsonParsers.asMap(response.data);
    if (body == null) {
      throw const ApiException(
        message: 'Format respons daftar Data Warga tidak valid.',
      );
    }

    final rawData = body['data'];
    final items = rawData is List
        ? rawData
            .map(JsonParsers.asMap)
            .whereType<Map<String, dynamic>>()
            .map(WargaModel.fromJson)
            .toList()
        : <WargaModel>[];

    final rawMeta = JsonParsers.asMap(body['meta']);
    final meta = rawMeta != null
        ? PaginationMetaModel.fromJson(rawMeta)
        : PaginationMetaModel(
            currentPage: page,
            lastPage: page,
            perPage: perPage,
            total: items.length,
          );

    return PaginatedWargaResult(items: items, meta: meta);
  }

  Future<WargaModel> getDetail(int id) async {
    final response = await _apiClient.get('/warga/$id');
    final body = JsonParsers.asMap(response.data);
    final data = JsonParsers.asMap(body?['data']);
    if (data == null) {
      throw const ApiException(
        message: 'Format respons detail Data Warga tidak valid.',
      );
    }
    return WargaModel.fromJson(data);
  }

  Future<WargaModel> create(WargaPayload payload) async {
    final formData = await payload.toFormData(isUpdate: false);
    final response = await _apiClient.post(
      '/warga',
      data: formData,
    );
    final body = JsonParsers.asMap(response.data);
    final data = JsonParsers.asMap(body?['data']);
    if (data == null) {
      throw const ApiException(
        message: 'Gagal memproses respons penyimpanan Data Warga.',
      );
    }
    return WargaModel.fromJson(data);
  }

  Future<WargaModel> update(int id, WargaPayload payload) async {
    final formData = await payload.toFormData(isUpdate: true);
    final response = await _apiClient.post(
      '/warga/$id',
      data: formData,
    );
    final body = JsonParsers.asMap(response.data);
    final data = JsonParsers.asMap(body?['data']);
    if (data == null) {
      throw const ApiException(
        message: 'Gagal memproses respons pembaruan Data Warga.',
      );
    }
    return WargaModel.fromJson(data);
  }

  Future<String> delete(int id) async {
    final response = await _apiClient.delete('/warga/$id');
    final body = JsonParsers.asMap(response.data);
    if (body != null && body['message'] != null) {
      return body['message'].toString();
    }
    return 'Data warga berhasil dihapus.';
  }

  Future<Uint8List> exportPdf({
    String search = '',
    String? jenisKelamin,
    String? statusWarga,
    int? kartuKeluargaId,
  }) async {
    final queryParams = _buildFilterParams(
      search: search,
      jenisKelamin: jenisKelamin,
      statusWarga: statusWarga,
      kartuKeluargaId: kartuKeluargaId,
    );

    final response = await _apiClient.getBytes(
      '/warga/export/pdf',
      queryParameters: queryParams,
      acceptHeader: 'application/pdf',
    );

    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) {
      throw const ApiException(
        message: 'File PDF yang diterima dari server kosong.',
      );
    }

    return Uint8List.fromList(bytes);
  }
}
