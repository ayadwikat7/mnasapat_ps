import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:mnaspat_ps/core/constants/api_constants.dart';
import 'package:mnaspat_ps/models/event_share_model.dart';

class EventShareService {
  Future<List<EventShareModel>> getSharesByEventId({
    required int eventId,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/api/EventShares/event/$eventId',
    );

    try {
      debugPrint('Calling event shares API: $uri');

      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
      );

      debugPrint('Shares status: ${response.statusCode}');
      debugPrint('Shares body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as List<dynamic>;

        return decoded
            .map((item) => EventShareModel.fromJson(item))
            .toList();
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('GET SHARES ERROR: $e');
      throw Exception('GET SHARES ERROR: $e');
    }
  }

  Future<EventShareModel> createShare({
    required int eventId,
    required String text,
    File? imageFile,
    String? token,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}/api/EventShares');

    try {
      debugPrint('Calling create share API: $uri');

      final request = http.MultipartRequest('POST', uri);

      request.fields['IslamicEventId'] = eventId.toString();

      if (text.trim().isNotEmpty) {
        request.fields['Text'] = text.trim();
      }

      if (imageFile != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'Image',
            imageFile.path,
          ),
        );
      }

      request.headers['accept'] = '*/*';

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Create share status: ${response.statusCode}');
      debugPrint('Create share body: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return EventShareModel.fromJson(decoded);
      }

      throw Exception('Status: ${response.statusCode}, Body: ${response.body}');
    } catch (e) {
      debugPrint('CREATE SHARE ERROR: $e');
      throw Exception('CREATE SHARE ERROR: $e');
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
}