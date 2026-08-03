import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:mnaspat_ps/core/constants/api_constants.dart';

class AuthService {
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse(ApiConstants.login);

    try {
      debugPrint('Calling login API: $uri');

      final response = await http
          .post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'accept': '*/*',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      )
          .timeout(
        const Duration(seconds: 15),
      );

      debugPrint('Login status: ${response.statusCode}');
      debugPrint('Login body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('LOGIN ERROR: $e');
      return false;
    }
  }
}