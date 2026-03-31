import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class VideoModel {
  final String id;
  final String title;
  final String author;
  final String thumbnailPath;
  final String videoPath;
  final int views;
  final int likes;
  final List<dynamic> comments;
  final String time;
  final String duration;
  final String? category;
  final String? status;

  VideoModel({
    required this.id,
    required this.title,
    required this.author,
    required this.thumbnailPath,
    required this.videoPath,
    required this.views,
    required this.likes,
    required this.comments,
    required this.time,
    required this.duration,
    this.category,
    this.status,
  });

  factory VideoModel.fromJson(Map<String, dynamic> json) => VideoModel(
        id: json['id'] ?? json['_id'],
        title: json['title'],
        author: json['author'] ?? 'Anonymous',
        thumbnailPath: json['thumbnailUrl'] ?? json['thumbnail'] ?? '',
        videoPath: json['videoUrl'] ?? json['videoPath'] ?? '',
        views: json['views'] ?? 0,
        likes: (json['likes'] is List) ? json['likes'].length : (json['likes'] ?? 0),
        comments: json['comments'] ?? [],
        time: json['time'] ?? 'Just now',
        duration: json['duration'] ?? '10:00', // Default duration for stream
        category: json['category'],
        status: json['status'],
      );
}

class VideoProvider with ChangeNotifier {
  List<VideoModel> _uploadedVideos = [];
  bool _isLoading = true;

  List<VideoModel> get uploadedVideos => _uploadedVideos;
  bool get isLoading => _isLoading;

  VideoProvider() {
    fetchVideos();
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<void> fetchVideos() async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:3001/api/videos'),
        headers: await _getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(response.body);
        _uploadedVideos = decoded.map((v) => VideoModel.fromJson(v)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching videos: $e");
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> likeVideo(String id) async {
    try {
      final response = await http.put(
        Uri.parse('http://127.0.0.1:3001/api/videos/$id/like'),
        headers: await _getAuthHeaders(),
      );
      if (response.statusCode == 200) {
        await fetchVideos();
      }
    } catch (e) {
      debugPrint("Error liking video: $e");
    }
  }

  Future<void> commentOnVideo(String id, String text) async {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:3001/api/videos/$id/comments'),
        headers: await _getAuthHeaders(),
        body: jsonEncode({'text': text}),
      );
      if (response.statusCode == 200) {
        await fetchVideos();
      }
    } catch (e) {
      debugPrint("Error commenting: $e");
    }
  }

  Future<void> recordView(String id) async {
    try {
      await http.post(
        Uri.parse('http://127.0.0.1:3001/api/videos/$id/view'),
        headers: await _getAuthHeaders(),
      );
      await fetchVideos();
    } catch (e) {
      debugPrint("Error recording view: $e");
    }
  }
}
