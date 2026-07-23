import 'dart:convert';

import 'package:http/http.dart' as http;

import '../dtos/user_dto.dart';

class UserService {
  UserService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  Future<List<UserDto>> fetchUsers() async {
    final response = await _client.get(Uri.parse(baseUrl));

    if (response.statusCode != 200) {
      throw Exception('Erreur HTTP ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    return decoded
        .map((item) => UserDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
