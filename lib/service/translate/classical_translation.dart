import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:modu_reader/config/shared_preference_provider.dart';
import 'package:modu_reader/service/translate/translate_cancel.dart';
import 'package:modu_reader/service/translate/translation_api_client.dart';

enum ClassicalTranslationEngine { ai, baidu, microsoft }

enum ClassicalTranslationDirection { toModern, toClassical }

/// Snapshot one explicitly started session; never switch providers mid-page.
class ClassicalTranslation {
  ClassicalTranslation({
    required this.engine,
    required this.config,
    this.direction = ClassicalTranslationDirection.toModern,
    Dio? client,
  }) : _client = client;

  factory ClassicalTranslation.current() {
    var engine = Prefs().classicalTranslationEngine;
    if (engine == ClassicalTranslationEngine.ai) {
      engine = ClassicalTranslationEngine.microsoft;
    }
    return ClassicalTranslation(
      engine: engine,
      config: Prefs().classicalTranslationConfig,
      direction: Prefs().classicalTranslationDirection,
    );
  }

  final ClassicalTranslationEngine engine;
  final Map<String, String> config;
  final ClassicalTranslationDirection direction;
  final Dio? _client;

  String get identity => sha256
      .convert(utf8.encode(jsonEncode([engine.name, direction.name, config])))
      .toString();

  Stream<String> translate(String text, TranslateCancelToken runner) async* {
    if (runner.isCancelled) return;
    final baidu = engine == ClassicalTranslationEngine.baidu;
    final modern = direction == ClassicalTranslationDirection.toModern;
    yield* TranslationApiClient(
      baidu ? TranslationApiEngine.baidu : TranslationApiEngine.microsoft,
      config,
      client: _client,
    ).translate(text,
        from: modern ? (baidu ? 'wyw' : 'lzh') : (baidu ? 'zh' : 'zh-Hans'),
        to: modern ? (baidu ? 'zh' : 'zh-Hans') : (baidu ? 'wyw' : 'lzh'),
        whenCancelled: runner.whenCancelled);
  }
}
