import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await ApiService.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    }, auth: false);

    if (response is Map<String, dynamic> && response.containsKey('token')) {
      final token = response['token'] as String;
      final fullName = response['fullName'] as String? ?? 'Utilisateur';
      final emailRes = response['email'] as String? ?? email;
      final username = response['username'] as String?;
      final userId = response['id'] != null ? (response['id'] as num).toInt() : null;
      await ApiService.saveSession(token, fullName, emailRes, username: username, userId: userId);
    }
    return response;
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    String? username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    return await ApiService.post('/auth/register', {
      'fullName': fullName.trim(),
      if (username != null && username.trim().isNotEmpty) 'username': username.replaceAll(RegExp(r'^@'), '').trim(),
      'email': email.trim(),
      'password': password,
      'confirmPassword': confirmPassword,
    }, auth: false);
  }

  static Future<void> logout() async {
    await ApiService.clearSession();
  }
}
