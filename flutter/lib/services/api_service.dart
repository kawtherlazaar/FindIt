import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config.dart';

class ApiService {
  static const String _tokenKey = 'jwt';
  static const String _userNameKey = 'user_fullname';
  static const String _userEmailKey = 'user_email';
  static const String _userUsernameKey = 'user_username';
  static const String _userIdKey = 'user_id';

  // --- TOKEN & USER MANAGEMENT ---
  static Future<void> saveSession(String token, String fullName, String email, {String? username, int? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userNameKey, fullName);
    await prefs.setString(_userEmailKey, email);
    if (username != null) await prefs.setString(_userUsernameKey, username);
    if (userId != null) await prefs.setInt(_userIdKey, userId);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userUsernameKey);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userUsernameKey);
    await prefs.remove(_userIdKey);
  }

  static Future<Map<String, String>> _getHeaders({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // --- HTTP GET ---
  static Future<dynamic> get(String path, {Map<String, String>? queryParams, bool auth = true}) async {
    final headers = await _getHeaders(auth: auth);
    var uri = Uri.parse('${AppConfig.baseUrl}$path');
    if (queryParams != null && queryParams.isNotEmpty) {
      uri = uri.replace(queryParameters: queryParams);
    }

    try {
      final response = await http.get(uri, headers: headers);
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur de connexion au serveur ($e)');
    }
  }

  // --- HTTP POST ---
  static Future<dynamic> post(String path, Map<String, dynamic> data, {bool auth = true}) async {
    final headers = await _getHeaders(auth: auth);
    final uri = Uri.parse('${AppConfig.baseUrl}$path');

    try {
      final response = await http.post(uri, headers: headers, body: jsonEncode(data));
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur réseau ou serveur inaccessible ($e)');
    }
  }

  // --- HTTP PUT ---
  static Future<dynamic> put(String path, Map<String, dynamic> data, {bool auth = true}) async {
    final headers = await _getHeaders(auth: auth);
    final uri = Uri.parse('${AppConfig.baseUrl}$path');

    try {
      final response = await http.put(uri, headers: headers, body: jsonEncode(data));
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur réseau ($e)');
    }
  }

  // --- HTTP DELETE ---
  static Future<dynamic> delete(String path, {bool auth = true}) async {
    final headers = await _getHeaders(auth: auth);
    final uri = Uri.parse('${AppConfig.baseUrl}$path');

    try {
      final response = await http.delete(uri, headers: headers);
      return _processResponse(response);
    } catch (e) {
      throw Exception('Erreur réseau ($e)');
    }
  }

  // --- MULTIPART PHOTO UPLOAD ---
  static MediaType _getMediaType(String filenameOrPath) {
    final lower = filenameOrPath.toLowerCase();
    if (lower.endsWith('.png')) {
      return MediaType('image', 'png');
    } else if (lower.endsWith('.webp')) {
      return MediaType('image', 'webp');
    } else if (lower.endsWith('.gif')) {
      return MediaType('image', 'gif');
    } else {
      return MediaType('image', 'jpeg');
    }
  }

  static String _ensureImageExtension(String filename) {
    final lower = filename.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg') || lower.endsWith('.png') || lower.endsWith('.webp') || lower.endsWith('.gif')) {
      return filename;
    }
    return '$filename.jpg';
  }

  static Future<dynamic> uploadFile(String path, String filePath, {String fieldName = 'file', bool auth = true}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    final request = http.MultipartRequest('POST', uri);

    if (auth) {
      final token = await getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    final safeFilename = _ensureImageExtension(filePath);
    final mediaType = _getMediaType(safeFilename);

    request.files.add(await http.MultipartFile.fromPath(
      fieldName,
      filePath,
      contentType: mediaType,
    ));

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Erreur d\'envoi du fichier ($e)');
    }
  }

  static Future<dynamic> uploadBytes(String path, Uint8List bytes, String filename, {String fieldName = 'file', bool auth = true}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    final request = http.MultipartRequest('POST', uri);

    if (auth) {
      final token = await getToken();
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }
    }

    final safeFilename = _ensureImageExtension(filename);
    final mediaType = _getMediaType(safeFilename);

    request.files.add(http.MultipartFile.fromBytes(
      fieldName,
      bytes,
      filename: safeFilename,
      contentType: mediaType,
    ));

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      return _processResponse(response);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Erreur d\'envoi du fichier ($e)');
    }
  }

  // --- PROCESS RESPONSE ---
  static dynamic _processResponse(http.Response response) {
    dynamic body;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } catch (_) {
        body = {'message': response.body};
      }
    } else {
      body = {};
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      final message = (body is Map && body.containsKey('message'))
          ? body['message']
          : 'Erreur HTTP ${response.statusCode}';
      throw Exception(message);
    }
  }
}
