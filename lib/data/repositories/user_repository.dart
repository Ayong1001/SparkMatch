import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:dating_app/data/models/users/user_model.dart';

class UserRepository {
  // Use localhost for iOS simulator/Android emulator
  // Android Emulator: 10.0.2.2
  // iOS Simulator: 127.0.0.1 or localhost
  final String baseUrl = 'http://127.0.0.1:8000'; 

  Future<User> createUser(User user, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': '${user.name.replaceAll(' ', '').toLowerCase()}@example.com', // Mock email generation
        'password': password,
        'name': user.name,
        'age': user.age,
        'bio': user.bio,
        'photo_url': user.photoUrl,
        'interests': user.interests,
        'trait_openness': user.openness,
        'trait_conscientiousness': user.conscientiousness,
        'trait_extraversion': user.extraversion,
        'trait_agreeableness': user.agreeableness,
        'trait_neuroticism': user.neuroticism,
      }),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create user: ${response.body}');
    }
  }

  Future<User> getUser(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$userId'));

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load user');
    }
  }

  Future<List<Map<String, dynamic>>> getMatches(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$userId/matches'));

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((item) => item as Map<String, dynamic>).toList();
    } else {
      throw Exception('Failed to load matches');
    }
  }
}
