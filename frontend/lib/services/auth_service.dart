import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/user_model.dart';

class LoginResult {
  const LoginResult({
    required this.token,
    required this.user,
  });

  final String token;
  final UserModel user;
}

class AuthService {
  AuthService(this._apiClient);

  final ApiClient _apiClient;

  Future<LoginResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/login',
      data: {
        'email': email.trim(),
        'password': password,
      },
    );

    final body = response.data;
    if (body is! Map<String, dynamic> || body['data'] is! Map<String, dynamic>) {
      throw const ApiException(message: 'Respons login dari server tidak valid.');
    }

    final data = body['data'] as Map<String, dynamic>;
    final token = data['token']?.toString() ?? '';
    final userJson = data['user'];

    if (token.isEmpty || userJson is! Map<String, dynamic>) {
      throw const ApiException(message: 'Token atau data pengguna tidak ditemukan.');
    }

    return LoginResult(
      token: token,
      user: UserModel.fromJson(userJson),
    );
  }

  Future<UserModel> fetchMe() async {
    final response = await _apiClient.get('/me');
    final body = response.data;
    if (body is! Map<String, dynamic> || body['data'] is! Map<String, dynamic>) {
      throw const ApiException(message: 'Gagal memuat profil pengguna.');
    }
    return UserModel.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _apiClient.post('/logout');
  }
}
