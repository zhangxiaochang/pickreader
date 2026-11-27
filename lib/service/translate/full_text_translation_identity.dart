import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:modu_reader/config/shared_preference_provider.dart';

import 'classical_translation.dart';
import 'index.dart';

String fullTextTranslationIdentity({
  ClassicalTranslation? classical,
  TranslateServiceProvider? provider,
}) {
  if (classical != null) return 'classical/${classical.identity}';

  final prefs = Prefs();
  final service = prefs.fullTextTranslateService;
  final selected = provider ?? service.provider;
  return sha256
      .convert(utf8.encode(jsonEncode([
        service.name,
        selected.service.name,
        prefs.fullTextTranslateFrom.code,
        prefs.fullTextTranslateTo.code,
        prefs.getTranslateServiceConfig(selected.service),
      ])))
      .toString();
}
