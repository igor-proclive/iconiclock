import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _kBrightnessKey = 'brightness';
  static const String _kUse24hKey = 'use24h';
  static const String _kClockColorKey = 'clockColor';

  Future<void> saveSettings({
    required double brightness,
    required bool use24h,
    required Color clockColor,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_kBrightnessKey, brightness);
      await prefs.setBool(_kUse24hKey, use24h);
      await prefs.setInt(_kClockColorKey, clockColor.value);
    } catch (e) {
      print("Error saving settings: $e");
      // Optionally, rethrow or handle the error as needed
    }
  }

  Future<Map<String, dynamic>> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final brightness = prefs.getDouble(_kBrightnessKey) ?? 1.0;
      final use24h = prefs.getBool(_kUse24hKey) ?? true;
      final clockColorValue = prefs.getInt(_kClockColorKey);
      final clockColor =
          clockColorValue != null ? Color(clockColorValue) : Colors.cyanAccent;

      return {
        'brightness': brightness,
        'use24h': use24h,
        'clockColor': clockColor,
      };
    } catch (e) {
      print("Error loading settings: $e");
      // Return default values if loading fails
      return {
        'brightness': 1.0,
        'use24h': true,
        'clockColor': Colors.cyanAccent,
      };
    }
  }
}
