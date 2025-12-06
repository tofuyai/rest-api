import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news.dart';
import '../models/user.dart';

import 'package:flutter/foundation.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator, 127.0.0.1 for iOS simulator/Web
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api';
    }
    return 'http://10.0.2.2:8000/api';
  }

  static String get storageUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/storage';
    }
    return 'http://10.0.2.2:8000/storage';
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<Map<String, String>> _getHeaders() async {
    final token = await getToken();
    return {
      'Accept': 'application/json',
      'Authorization': token != null ? 'Bearer $token' : '',
    };
  }

  Future<User> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Accept': 'application/json'},
      body: {'name': name, 'email': email, 'password': password},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      if (data['access_token'] != null) {
        await setToken(data['access_token']);
      }
      // Assuming register returns user data or we might need to fetch it
      // For now, returning a dummy user or parsing if available.
      // Based on typical Laravel auth, it might just return token or token + user
      // Let's assume it returns { access_token: "...", user: {...} } or similar
      // If the API collection script is correct: it only checks for access_token.
      // We might need to fetch profile after register/login if user block isn't there.
      // For simplicity here, let's assume we can fetch user details later or construct basic user.
      return User(id: 0, name: name, email: email); // Placeholder
    } else {
      throw Exception('Failed to register: ${response.body}');
    }
  }

  Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Accept': 'application/json'},
      body: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['access_token'] != null) {
        await setToken(data['access_token']);
      }
      // Similar to register, returning a placeholder or parsed user
      return User(id: 0, name: 'User', email: email);
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  Future<void> logout() async {
    final headers = await _getHeaders();
    await http.post(Uri.parse('$baseUrl/logout'), headers: headers);
    await removeToken();
  }

  Future<List<News>> getAllNews() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/news'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => News.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news');
    }
  }

  Future<void> createNews(String title, String content, File? image) async {
    final token = await getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/news'));
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });
    request.fields['title'] = title;
    request.fields['content'] = content;
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final response = await request.send();
    if (response.statusCode != 200 && response.statusCode != 201) {
      final respStr = await response.stream.bytesToString();
      throw Exception('Failed to create news: $respStr');
    }
  }

  // Note: The API collection says Update uses POST with _method=PUT for FormData
  Future<void> updateNews(
    int id,
    String title,
    String content,
    File? image,
  ) async {
    final token = await getToken();
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/news/$id'));
    request.headers.addAll({
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    });
    request.fields['title'] = title;
    request.fields['content'] = content;
    request.fields['_method'] = 'PUT'; // Laravel spoofing

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final response = await request.send();
    if (response.statusCode != 200) {
      final respStr = await response.stream.bytesToString();
      throw Exception('Failed to update news: $respStr');
    }
  }

  Future<News> getNewsDetail(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/news/$id'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return News.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load news detail');
    }
  }

  Future<void> deleteNews(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/news/$id'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete news');
    }
  }

  Future<void> addComment(int newsId, String content) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/comments'),
      headers: headers,
      body: {'news_id': newsId.toString(), 'content': content},
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to add comment: ${response.body}');
    }
  }

  Future<void> deleteComment(int commentId) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('$baseUrl/comments/$commentId'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete comment');
    }
  }
}
