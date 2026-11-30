import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/kartu_keluarga_model.dart';
import '../models/pagination_meta_model.dart';

class PaginatedKartuKeluargaResult {
  const PaginatedKartuKeluargaResult({
    required this.items,
    required this.meta,
  });

  final List<KartuKeluargaModel> items;
  final PaginationMetaModel meta;
}

class KartuKeluargaService {
  KartuKeluargaService(this._apiClient);

  final ApiClient _apiClient;

  Future<PaginatedKartuKeluargaResult> getList({
    String search = '',
    int page = 1,
    int perPage = AppConstants.defaultPerPage,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'per_page': perPage,
    };
    if (search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    final response = await _apiClient.get(
      '/kartu-keluarga',
      queryParameters: queryParams,
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format respons daftar Kartu Keluarga tidak valid.',
      );
    }

    final rawData = body['data'];
    final items = rawData is List
        ? rawData
            .whereType<Map<String, dynamic>>()
            .map(KartuKeluargaModel.fromJson)
            .toList()
        : <KartuKeluargaModel>[];

    final rawMeta = body['meta'];
    final meta = rawMeta is Map<String, dynamic>
        ? PaginationMetaModel.fromJson(rawMeta)
        : PaginationMetaModel(
            currentPage: page,
            lastPage: page,
            perPage: perPage,
            total: items.length,
          );

    return PaginatedKartuKeluargaResult(items: items, meta: meta);
  }

  Future<List<KartuKeluargaModel>> getAll({String search = ''}) async {
    final queryParams = <String, dynamic>{'all': 'true'};
    if (search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }

    final response = await _apiClient.get(
      '/kartu-keluarga',
      queryParameters: queryParams,
    );

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format respons daftar seluruh Kartu Keluarga tidak valid.',
      );
    }

    final rawData = body['data'];
    if (rawData is! List) {
      return const [];
    }

    return rawData
        .whereType<Map<String, dynamic>>()
        .map(KartuKeluargaModel.fromJson)
        .toList();
  }

  Future<KartuKeluargaModel> getDetail(int id) async {
    final response = await _apiClient.get('/kartu-keluarga/$id');
    final body = response.data;
    if (body is! Map<String, dynamic> || body['data'] is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format respons detail Kartu Keluarga tidak valid.',
      );
    }
    return KartuKeluargaModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<KartuKeluargaModel> create(KartuKeluargaPayload payload) async {
    final response = await _apiClient.post(
      '/kartu-keluarga',
      data: payload.toJson(),
    );
    final body = response.data;
    if (body is! Map<String, dynamic> || body['data'] is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Gagal memproses respons penyimpanan Kartu Keluarga.',
      );
    }
    return KartuKeluargaModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<KartuKeluargaModel> update(int id, KartuKeluargaPayload payload) async {
    final response = await _apiClient.put(
      '/kartu-keluarga/$id',
      data: payload.toJson(),
    );
    final body = response.data;
    if (body is! Map<String, dynamic> || body['data'] is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Gagal memproses respons pembaruan Kartu Keluarga.',
      );
    }
    return KartuKeluargaModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<String> delete(int id) async {
    final response = await _apiClient.delete('/kartu-keluarga/$id');
    final body = response.data;
    if (body is Map<String, dynamic> && body['message'] != null) {
      return body['message'].toString();
    }
    return 'Data Kartu Keluarga berhasil dihapus.';
  }
}
