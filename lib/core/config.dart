import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Config {
  static late String apiBaseUrl;

  static Future<void> init() async {
    try {
      final raw = await rootBundle.loadString('assets/config.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      apiBaseUrl = json['apiBaseUrl'] ?? '';
    } catch (_) {
      apiBaseUrl = '';
    }
  }
}
