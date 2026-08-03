import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:mnaspat_ps/core/constants/api_constants.dart';
import 'package:mnaspat_ps/models/DailyGoodDeedModel.dart';

class DailyGoodDeedService {
  Future<DailyGoodDeedModel> getTodayGoodDeed({
    required DateTime date,
    required String lang,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/api/DailyGoodDeeds/today',
    ).replace(
      queryParameters: {
        'date': _formatDate(date),
        'lang': lang,
      },
    );

    try {
      debugPrint('Calling daily good deed by date API: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      debugPrint('Daily good deed status: ${response.statusCode}');
      debugPrint('Daily good deed body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return DailyGoodDeedModel.fromJson(decoded);
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('DAILY GOOD DEED BY DATE ERROR: $e');
      throw Exception('DAILY GOOD DEED BY DATE ERROR: $e');
    }
  }

  Future<DailyGoodDeedModel> getGoodDeedByEventId({
    required int eventId,
    required String lang,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/api/DailyGoodDeeds/event/$eventId',
    ).replace(
      queryParameters: {
        'lang': lang,
      },
    );

    try {
      debugPrint('Calling daily good deed by event API: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      debugPrint('Daily good deed by event status: ${response.statusCode}');
      debugPrint('Daily good deed by event body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return DailyGoodDeedModel.fromJson(decoded);
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('DAILY GOOD DEED BY EVENT ERROR: $e');
      throw Exception('DAILY GOOD DEED BY EVENT ERROR: $e');
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}