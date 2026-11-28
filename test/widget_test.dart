import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nusa_info/models/post.dart';
import 'package:nusa_info/screens/home_screen.dart';
import 'package:nusa_info/services/post_service.dart';

PostService _serviceWith(MockClient client) => PostService(client: client);

void main() {
  test('Post fromJson dan toJson', () {
    final post = Post.fromJson({
      'id': 1,
      'userId': 2,
      'title': 'Judul',
      'body': 'Isi',
    });
    expect(post.id, 1);
    expect(post.userId, 2);
    expect(post.toJson(), {
      'id': 1,
      'userId': 2,
      'title': 'Judul',
      'body': 'Isi',
    });
  });

  test('fetchPosts mengubah JSON menjadi daftar Post', () async {
    final service = _serviceWith(MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/posts');
      return http.Response(
        jsonEncode([
          {'id': 1, 'userId': 1, 'title': 'Judul Satu', 'body': 'Isi satu'},
          {'id': 2, 'userId': 2, 'title': 'Judul Dua', 'body': 'Isi dua'},
        ]),
        200,
      );
    }));

    final posts = await service.fetchPosts();
    expect(posts.length, 2);
    expect(posts.first.title, 'Judul Satu');
  });

  test('Status code 500 melempar ApiException', () async {
    final service = _serviceWith(
      MockClient((request) async => http.Response('error', 500)),
    );
    expect(service.fetchPosts(), throwsA(isA<ApiException>()));
  });

  test('createPost mengirim POST dengan body JSON', () async {
    final service = _serviceWith(MockClient((request) async {
      expect(request.method, 'POST');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['title'], 'Pengumuman baru');
      return http.Response(
        jsonEncode({...body, 'id': 101}),
        201,
      );
    }));

    final created = await service.createPost(
      const Post(id: 0, userId: 1, title: 'Pengumuman baru', body: 'Isi pengumuman'),
    );
    expect(created.id, 101);
  });

  testWidgets('Home menampilkan daftar pengumuman', (tester) async {
    final service = _serviceWith(MockClient((request) async {
      return http.Response(
        jsonEncode([
          {'id': 1, 'userId': 1, 'title': 'Judul Satu', 'body': 'Isi satu'},
        ]),
        200,
      );
    }));

    await tester.pumpWidget(MaterialApp(home: HomeScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Judul Satu'), findsOneWidget);
  });

  testWidgets('Home menampilkan error dan tombol Coba Lagi', (tester) async {
    final service = _serviceWith(
      MockClient((request) async => http.Response('error', 500)),
    );

    await tester.pumpWidget(MaterialApp(home: HomeScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Coba Lagi'), findsOneWidget);
  });
}
