import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

import '../models/user.dart';

class Api {
  final String apiBaseUrl = 'http://localhost:3000/api/pcd0/client';
  final storage = FlutterSecureStorage();

  Future<bool> signIn(UserCredentials credentials) async {
    final url = Uri.parse('$apiBaseUrl/sign-in');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(credentials.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: 'token', value: data['jwt']);
      await storage.write(key: 'userName', value: data['client']['userName']);
      await storage.write(key: 'email', value: data['client']['email']);
      print('Login successful');
      return true;
    } else {
      print('Login failed');
      return false;
    }
  }

  Future<bool> signUp(User user) async {
    final url = Uri.parse('$apiBaseUrl/sign-up');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      // await storage.write(key: 'token', value: data['token']);
      print(data['message']);
      return true;
    } else {
      print('signing failed');
      return false;
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'token');
  }

  Future<bool> isLoggedIn() async {
    final token = await storage.read(key: 'token');
    return token != null;
  }
}