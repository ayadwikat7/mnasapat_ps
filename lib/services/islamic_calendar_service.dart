import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:mnaspat_ps/core/constants/api_constants.dart';
import 'package:mnaspat_ps/models/islamic_calendar_model.dart';

class IslamicCalendarService {
  Future<void> ensureNextYearEvents() async {
    final uri = Uri.parse(ApiConstants.ensureNextYearEvents).replace(
      queryParameters: {
        'country': 'Palestine',
      },
    );

    try {
      debugPrint('Calling ensure next year API: $uri');

      final response = await http.post(uri).timeout(
        const Duration(seconds: 45),
      );

      debugPrint('Ensure status: ${response.statusCode}');
      debugPrint('Ensure body: ${response.body}');
    } catch (e) {
      debugPrint('Ensure next year error: $e');
    }
  }

  Future<IslamicCalendarModel> getIslamicCalendar({
    required DateTime date,
    required int adjustment,
    required String lang,
  }) async {
    final dateAfterOneYear = DateTime(
      date.year + 1,
      date.month,
      date.day,
    );

    final uri = Uri.parse(ApiConstants.islamicCalendar).replace(
      queryParameters: {
        'date': _formatDate(dateAfterOneYear),
        'adjustment': adjustment.toString(),
        'lang': lang,
      },
    );

    try {
      debugPrint('Calling calendar API: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      debugPrint('Calendar status: ${response.statusCode}');
      debugPrint('Calendar body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return IslamicCalendarModel.fromJson(decoded);
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('Calendar API ERROR: $e');
      throw Exception('Calendar API ERROR: $e');
    }
  }

  Future<CalendarEventDetailsModel> getEventDetails({
    required int eventId,
    required String lang,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.islamicCalendar}/events/$eventId',
    ).replace(
      queryParameters: {
        'lang': lang,
      },
    );

    try {
      debugPrint('Calling event details API: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      debugPrint('Event details status: ${response.statusCode}');
      debugPrint('Event details body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return CalendarEventDetailsModel.fromJson(decoded);
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('Event details API ERROR: $e');
      throw Exception('Event details API ERROR: $e');
    }
  }

  String getFullImageUrl(String imageUrl) {
    if (imageUrl.isEmpty) {
      return '';
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }

    if (imageUrl.startsWith('/')) {
      return '${ApiConstants.baseUrl}$imageUrl';
    }

    return '${ApiConstants.baseUrl}/$imageUrl';
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}