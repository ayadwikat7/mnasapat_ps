import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:mnaspat_ps/core/constants/api_constants.dart';
import 'package:mnaspat_ps/models/ai_good_deed_model.dart';

class AiGoodDeedService {
  Future<AiGoodDeedModel> generateGoodDeedByEventId({
    required int eventId,
    required String lang,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/api/AiGoodDeeds/event/$eventId',
    ).replace(
      queryParameters: {
        'lang': lang,
      },
    );

    try {
      debugPrint('Calling AI good deed API: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 30),
      );

      debugPrint('AI good deed status: ${response.statusCode}');
      debugPrint('AI good deed body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return AiGoodDeedModel.fromJson(decoded);
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('AI GOOD DEED ERROR: $e');
      throw Exception('AI GOOD DEED ERROR: $e');
    }
  }
}