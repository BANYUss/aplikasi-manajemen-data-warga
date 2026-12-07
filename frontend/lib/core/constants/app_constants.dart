class AppConstants {
  AppConstants._();

  static const String appName = 'Manajemen Data Warga';
  static const String appSubtitle = 'Sistem Administrasi Kependudukan';

  static const String defaultBaseUrl =
      'https://aplikasi-manajemen-data-warga-production.up.railway.app/api';

  // SharedPreferences keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'auth_user';
  static const String baseUrlKey = 'api_base_url';

  // Demo accounts from DatabaseSeeder.php
  static const String demoAdminEmail = 'admin@efea.test';
  static const String demoPetugasEmail = 'petugas@efea.test';
  static const String demoPassword = 'password';

  // Pagination default
  static const int defaultPerPage = 10;
}
