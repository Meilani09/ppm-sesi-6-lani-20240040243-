import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/comment.dart';
import '../models/post.dart';

/// Error yang sudah diterjemahkan menjadi pesan ramah pengguna.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Semua request HTTP aplikasi ada di sini.
/// Urutan di setiap method: (1) buat alamat, (2) kirim request,
/// (3) cek status code, (4) ubah JSON menjadi objek.
class PostService {
  PostService({http.Client? client}) : _client = client ?? http.Client();

  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  static const Duration _timeout = Duration(seconds: 10);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json; charset=UTF-8',
  };

  final http.Client _client;

  /// GET /posts
  Future<List<Post>> fetchPosts() {
    return _guard(() async {
      final uri = Uri.parse('$baseUrl/posts'); // 1. alamat
      final response = await _client.get(uri).timeout(_timeout); // 2. kirim
      _checkStatus(response, const [200]); // 3. cek status
      final list = jsonDecode(response.body) as List<dynamic>; // 4. JSON -> objek
      return list
          .map((item) => Post.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  /// GET /posts/{id}/comments
  Future<List<Comment>> fetchComments(int postId) {
    return _guard(() async {
      final uri = Uri.parse('$baseUrl/posts/$postId/comments');
      final response = await _client.get(uri).timeout(_timeout);
      _checkStatus(response, const [200]);
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((item) => Comment.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  /// POST /posts
  Future<Post> createPost(Post post) {
    return _guard(() async {
      final uri = Uri.parse('$baseUrl/posts');
      final response = await _client
          .post(uri, headers: _jsonHeaders, body: jsonEncode(post.toJson()))
          .timeout(_timeout);
      _checkStatus(response, const [200, 201]);
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Post.fromJson(json);
    });
  }

  void _checkStatus(http.Response response, List<int> expected) {
    if (expected.contains(response.statusCode)) return;

    final code = response.statusCode;
    if (code == 404) {
      throw ApiException('Data tidak ditemukan (kode $code).');
    }
    if (code >= 500) {
      throw ApiException('Server sedang bermasalah (kode $code). Coba lagi nanti.');
    }
    throw ApiException('Permintaan gagal (kode $code).');
  }

  /// Menerjemahkan error teknis menjadi pesan yang mudah dipahami.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.',
      );
    } on TimeoutException {
      throw const ApiException('Koneksi terlalu lama merespons. Coba lagi.');
    } on FormatException {
      throw const ApiException('Format data dari server tidak valid.');
    }
  }
}
