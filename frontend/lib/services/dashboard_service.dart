import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/dashboard_summary_model.dart';

class DashboardService {
  DashboardService(this._apiClient);

  final ApiClient _apiClient;

  Future<DashboardSummaryModel> getSummary() async {
    final response = await _apiClient.get('/dashboard');
    final body = response.data;
    if (body is! Map<String, dynamic> || body['data'] is! Map<String, dynamic>) {
      throw const ApiException(message: 'Format respons dashboard tidak valid.');
    }
    return DashboardSummaryModel.fromJson(body['data'] as Map<String, dynamic>);
  }
}
