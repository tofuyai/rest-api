import 'dart:io';
import 'package:flutter/material.dart';
import '../models/news.dart';
import '../services/api_service.dart';

class NewsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<News> _newsList = [];
  News? _selectedNews;
  bool _isLoading = false;

  List<News> get newsList => _newsList;
  News? get selectedNews => _selectedNews;
  bool get isLoading => _isLoading;

  Future<void> fetchNews() async {
    _isLoading = true;
    notifyListeners();
    try {
      _newsList = await _apiService.getAllNews();
    } catch (e) {
      print(e);
      // Handle error gracefully or rethrow
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchNewsDetail(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      _selectedNews = await _apiService.getNewsDetail(id);
    } catch (e) {
      print(e);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createNews(String title, String content, File? image) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.createNews(title, content, image);
      await fetchNews(); // Refresh list
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateNews(
    int id,
    String title,
    String content,
    File? image,
  ) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.updateNews(id, title, content, image);
      await fetchNews();
      if (_selectedNews != null && _selectedNews!.id == id) {
        await fetchNewsDetail(id); // Refresh detail
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteNews(int id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.deleteNews(id);
      _newsList.removeWhere((news) => news.id == id);
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addComment(int newsId, String content) async {
    try {
      await _apiService.addComment(newsId, content);
      await fetchNewsDetail(newsId);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteComment(int newsId, int commentId) async {
    try {
      await _apiService.deleteComment(commentId);
      await fetchNewsDetail(newsId);
    } catch (e) {
      rethrow;
    }
  }
}
