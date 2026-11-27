import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

enum QuerySection {
  translation('翻译', 'Translation');

  const QuerySection(this.zh, this.en);
  final String zh, en;
  static const comprehensive = [translation];
}

class UnifiedQueryPreferences {
  static const key = 'unifiedQueryPreferences';
  Set<QuerySection> included = QuerySection.comprehensive.toSet();
  List<QuerySection> order = [...QuerySection.comprehensive];
  bool smartOrder = true, useContext = true, manualAi = false;
  String knowledgePrompt = '', classicalPrompt = '';

  static UnifiedQueryPreferences load(SharedPreferences prefs) {
    final result = UnifiedQueryPreferences();
    try {
      final raw = jsonDecode(prefs.getString(key) ?? '{}');
      if (raw is! Map) return result;
      if (raw['included'] is List) {
        result.included = QuerySection.comprehensive
            .where((s) => (raw['included'] as List).contains(s.name))
            .toSet();
      }
      if (raw['order'] is List) {
        result.order = <QuerySection>{
          for (final name in raw['order'])
            ...QuerySection.comprehensive.where((s) => s.name == name),
          ...QuerySection.comprehensive
        }.toList();
      }
      result.smartOrder = raw['smartOrder'] != false;
      result.useContext = raw['useContext'] != false;
      result.manualAi = raw['manualAi'] == true;
      for (final field in ['knowledgePrompt', 'classicalPrompt']) {
        final value = raw[field];
        if (value is String && value.length <= 8000) {
          if (field == 'knowledgePrompt') result.knowledgePrompt = value;
          if (field == 'classicalPrompt') result.classicalPrompt = value;
        }
      }
    } catch (_) {/* Invalid local settings use the defaults. */}
    return result;
  }

  Future<void> save(SharedPreferences prefs) async {
    if (!await prefs.setString(
        key,
        jsonEncode({
          'included': included.map((s) => s.name).toList(),
          'order': order.map((s) => s.name).toList(),
          'smartOrder': smartOrder,
          'useContext': useContext,
          'manualAi': manualAi,
          'knowledgePrompt': knowledgePrompt,
          'classicalPrompt': classicalPrompt,
        }))) {
      throw StateError('Could not save lookup preferences');
    }
  }
}

List<QuerySection> queryOrder(String text, UnifiedQueryPreferences prefs) {
  final order =
      !prefs.smartOrder ? prefs.order : QuerySection.comprehensive;
  return order.where(prefs.included.contains).toList();
}
