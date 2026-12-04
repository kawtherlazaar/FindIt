import 'dart:typed_data';
import '../models/app_user.dart';
import 'api_service.dart';

class UserService {
  static Future<AppUser?> getMyProfile() async {
    try {
      final res = await ApiService.get('/users/me');
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return AppUser.fromJson(res);
      }
    } catch (_) {}

    // Fallback depuis les préférences partagées
    final name = await ApiService.getUserName();
    final email = await ApiService.getUserEmail();
    if (email != null && email.isNotEmpty) {
      final defaultUsername = email.split('@')[0];
      return AppUser(
        id: 1,
        fullName: name ?? 'Utilisateur',
        username: defaultUsername,
        email: email,
      );
    }
    return null;
  }

  static Future<AppUser?> updateProfile({
    String? fullName,
    String? username,
    String? phone,
    String? avatarUrl,
  }) async {
    final body = <String, String>{};
    if (fullName != null) body['fullName'] = fullName;
    if (username != null) body['username'] = username;
    if (phone != null) body['phone'] = phone;
    if (avatarUrl != null) body['avatarUrl'] = avatarUrl;

    try {
      final res = await ApiService.put('/users/me', body);
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return AppUser.fromJson(res);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  static Future<AppUser?> uploadAvatar(String filePath) async {
    try {
      final res = await ApiService.uploadFile('/users/me/avatar', filePath);
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return AppUser.fromJson(res);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  static Future<AppUser?> uploadAvatarBytes(Uint8List bytes, String filename) async {
    try {
      final res = await ApiService.uploadBytes('/users/me/avatar', bytes, filename);
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return AppUser.fromJson(res);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  static Future<AppUser?> deleteAvatar() async {
    try {
      final res = await ApiService.delete('/users/me/avatar');
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return AppUser.fromJson(res);
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  static Future<bool> checkUsernameAvailable(String username) async {
    try {
      final res = await ApiService.get('/users/check-username', queryParams: {'username': username});
      if (res is Map<String, dynamic> && res.containsKey('available')) {
        return res['available'] == true;
      }
    } catch (_) {}
    return true;
  }

  static Future<List<AppUser>> searchUsers(String query) async {
    try {
      final res = await ApiService.get('/users/search', queryParams: {'q': query});
      if (res is List) {
        return res.map((e) => AppUser.fromPublicJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<AppUser?> getPublicProfile(int userId) async {
    try {
      final res = await ApiService.get('/users/$userId');
      if (res is Map<String, dynamic> && res.containsKey('id')) {
        return AppUser.fromPublicJson(res);
      }
    } catch (_) {}
    return null;
  }
}
