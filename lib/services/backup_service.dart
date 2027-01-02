import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PawketBackupService {
  static Future<String> exportToJson() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final key in prefs.getKeys()) {
      final value = prefs.get(key);
      if (value is List<String>) {
        data[key] = {'type': 'stringList', 'value': value};
      } else if (value is bool) {
        data[key] = {'type': 'bool', 'value': value};
      } else if (value is int) {
        data[key] = {'type': 'int', 'value': value};
      } else if (value is double) {
        data[key] = {'type': 'double', 'value': value};
      } else if (value is String) {
        data[key] = {'type': 'string', 'value': value};
      }
    }
    return jsonEncode({
      'app': 'pawket',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'data': data,
    });
  }

  /// Restores all typed entries from a JSON string created by [exportToJson].
  /// Returns the number of restored keys.
  static Future<int> importFromJson(String rawJson) async {
    final decoded = jsonDecode(rawJson.trim());
    if (decoded is! Map<String, dynamic> || decoded['data'] is! Map) {
      throw const FormatException('Invalid Pawket backup format.');
    }

    final prefs = await SharedPreferences.getInstance();
    final data = decoded['data'] as Map<String, dynamic>;
    var count = 0;

    for (final entry in data.entries) {
      final key = entry.key;
      final wrapped = entry.value;
      if (wrapped is Map<String, dynamic>) {
        final type = wrapped['type'] as String?;
        final value = wrapped['value'];
        switch (type) {
          case 'stringList':
            if (value is List) {
              await prefs.setStringList(
                key,
                value.map((e) => e.toString()).toList(),
              );
              count++;
            }
            break;
          case 'bool':
            if (value is bool) {
              await prefs.setBool(key, value);
              count++;
            }
            break;
          case 'int':
            if (value is int) {
              await prefs.setInt(key, value);
              count++;
            }
            break;
          case 'double':
            if (value is num) {
              await prefs.setDouble(key, value.toDouble());
              count++;
            }
            break;
          case 'string':
            if (value is String) {
              await prefs.setString(key, value);
              count++;
            }
            break;
        }
      }
    }

    if (count == 0) {
      throw const FormatException('No backup entries found.');
    }
    return count;
  }
}
