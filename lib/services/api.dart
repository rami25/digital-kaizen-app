import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

import '../models/user.dart';

class Api {
  final String apiBaseUrl = 'http://127.0.0.1:8000';
  final storage = FlutterSecureStorage();
  Future<bool> signUp(User user) async {
    final url = Uri.parse('$apiBaseUrl/auth/register');
    print('Calling: $url');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );
    if (response.statusCode == 200) {
      print(response);
      // final data = jsonDecode(response.body);
      // await storage.write(key: 'token', value: data['token']['access_token']);
      // await storage.write(key: 'first_name', value: data['first_name']);
      // await storage.write(key: 'id', value: data['id']);
      print('Register successful');
      return true;
    } else {
      print('Register failed');
      return false;
    }
  }
  Future<bool> signIn(UserCredentials credentials) async {
    final url = Uri.parse('$apiBaseUrl/auth/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(credentials.toJson()),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await storage.write(key: 'token', value: data['token']['access_token']);
      await storage.write(key: 'first_name', value: data['first_name']);
      await storage.write(key: 'id', value: data['id']);
      print('Login successful');
      return true;
    } else {
      print('Login failed');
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
  // manage users
  Future<bool> addUser(User, user) async {
    return true;
  }
  Future<bool> updateUser(User, user) async {
    return true;
  }
  Future<bool> deleteUser(User, user) async {
    return true;
  }
}