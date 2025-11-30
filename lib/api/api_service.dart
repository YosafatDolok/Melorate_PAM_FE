import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const baseUrl = 'http://10.0.2.2:8000/api';
  static const storage = FlutterSecureStorage();

  // ---------------- Auth ----------------
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: 'token', value: data['token']);
      final roleId = data['user']?['role_id']?.toString() ?? '2';
      await storage.write(key: 'role_id', value: roleId);
      return data;
    } else {
      throw Exception(jsonDecode(response.body)['error'] ?? 'Login failed');
    }
  }

  static Future<Map<String, dynamic>> register(
      String username, String email, String password, String confirmPassword) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'password_confirmation': confirmPassword,
        'role_id': 2
      }),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception(jsonDecode(response.body)['message'] ?? 'Registration failed');
    }
  }

  static Future<String> getRoleId() async {
    final roleId = await storage.read(key: 'role_id');
    return roleId ?? '2';
  }

  // ---------------- Albums ----------------
  static Future<List<dynamic>> getAlbums() async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/albums'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load albums');
    }
  }

  static Future<Map<String, dynamic>> getAlbumDetail(int id) async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/albums/$id'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load album details');
    }
  }

  // ---------------- Songs ----------------
  static Future<Map<String, dynamic>> getSongDetail(int id) async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/songs/$id'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load song details');
    }
  }

  // ---------------- Reviews ----------------
  static Future<List<dynamic>> getReviews({int? albumId, int? songId}) async {
    final token = await storage.read(key: 'token');

    String url;
    if (albumId != null) {
      url = '$baseUrl/reviews/$albumId?type=album';
    } else if (songId != null) {
      url = '$baseUrl/reviews/$songId?type=song';
    } else {
      throw Exception('Either albumId or songId must be provided');
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 404) {
      return [];
    } else {
      throw Exception('Failed to load reviews');
    }
  }

  static Future<void> addReview({
    int? albumId,
    int? songId,
    required int rating,
    String? reviewText,
  }) async {
    final token = await storage.read(key: 'token');
    final response = await http.post(
      Uri.parse('$baseUrl/reviews'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'album_id': albumId,
        'song_id': songId,
        'rating': rating,
        'review_text': reviewText,
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to submit review');
    }
  }

  static Future<void> updateReview({
    required int reviewId,
    required int rating,
    String? reviewText,
  }) async {
    final token = await storage.read(key: 'token');
    final response = await http.put(
      Uri.parse('$baseUrl/reviews/$reviewId'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'rating': rating, 'review_text': reviewText}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update review');
    }
  }

  static Future<void> deleteReview(int reviewId) async {
    final token = await storage.read(key: 'token');
    final response = await http.delete(
      Uri.parse('$baseUrl/reviews/$reviewId'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete review');
    }
  }

  // ---------------- Artists ----------------
  static Future<Map<String, dynamic>> getArtistDetails(int id) async {
    final token = await storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('$baseUrl/artists/$id'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load artist details');
    }
  }

  // ---------------- Playlists ----------------
static Future<List<dynamic>> getPlaylists() async {
  final token = await storage.read(key: 'token');
  final response = await http.get(
    Uri.parse('$baseUrl/playlists'),
    headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
  );
  if (response.statusCode == 200) {
    return jsonDecode(response.body);
  } else {
    throw Exception('Failed to load playlists');
  }
}

static Future<void> createPlaylist(String name, String? description) async {
  final token = await storage.read(key: 'token');
  final response = await http.post(
    Uri.parse('$baseUrl/playlists'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({
      'playlist_name': name,
      'playlist_description': description,
    }),
  );

  if (response.statusCode != 201) {
    throw Exception('Failed to create playlist');
  }
}

static Future<void> addSongToPlaylist(int playlistId, int songId) async {
  final token = await storage.read(key: 'token');
  final response = await http.post(
    Uri.parse('$baseUrl/playlists/$playlistId/add-song'),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({'song_id': songId}),
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to add song to playlist');
  }
}

static Future<void> removeSongFromPlaylist(int playlistId, int songId) async {
  final token = await storage.read(key: 'token');
  final response = await http.delete(
    Uri.parse('$baseUrl/playlists/$playlistId/remove-song/$songId'),
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  );
  if (response.statusCode != 200) {
    throw Exception('Failed to remove song from playlist');
  }
}

}
