import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../models/dashboard_summary_model.dart';
import '../services/dashboard_service.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider(this._dashboardService);

  final DashboardService _dashboardService;

  DashboardSummaryModel? _summary;
  bool _isLoading = false;
  String? _errorMessage;

  DashboardSummaryModel? get summary => _summary;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchSummary({bool silent = false}) async {
    if (!silent) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      _summary = await _dashboardService.getSummary();
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Gagal memuat ringkasan dashboard.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _summary = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}
