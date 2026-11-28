import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

/// Nom d'un pays dans la langue de l'app, depuis son code ISO 3166 (« NL »).
///
/// Le serveur rend des CODES pour `country` (`get_artist_details`,
/// `search_artists`… — 2026-11-19); Dart n'a aucune table de noms localisés.
/// Le SYSTÈME en a une: canal `rewamp/country_names` (`all` → {code: nom}
/// pour toute la liste ISO, dans la langue demandée) sur iOS, macOS et
/// Android. Ailleurs (Windows, Linux) repli sur la table publique
/// `country_names` du serveur, en ANGLAIS.
///
/// Chargée UNE fois par langue, dès que l'app connaît la sienne
/// (`MaterialApp.builder`); la consultation est synchrone. Tant que rien
/// n'est chargé — ou pour une valeur qui n'est pas un code à deux lettres,
/// comme les noms anglais que d'autres champs portent encore (`countries`,
/// hub de collection) — la valeur est rendue telle quelle.
class CountryNames {
  CountryNames._();
  static final instance = CountryNames._();

  static const _channel = MethodChannel('rewamp/country_names');
  static final _code = RegExp(r'^[A-Za-z]{2}$');

  Map<String, String> _names = const {};
  String? _lang;

  /// Lance le chargement pour [lang] (idempotent, sans attente).
  void ensure(String lang) {
    if (_lang == lang) return;
    _lang = lang;
    _load(lang);
  }

  Future<void> _load(String lang) async {
    Map<String, String>? names;
    try {
      final m = await _channel.invokeMapMethod<String, String>('all', {'lang': lang});
      if (m != null && m.isNotEmpty) names = m;
    } on MissingPluginException {
      // Windows / Linux: pas d'implémentation native.
    } catch (_) {}
    names ??= await _fromServer();
    if (_lang == lang && names != null) _names = names;
  }

  static Future<Map<String, String>?> _fromServer() async {
    try {
      final r = await http
          .get(Uri.parse('https://api.rewamp.app/country_names?select=code,name'))
          .timeout(const Duration(seconds: 15));
      if (r.statusCode != 200) return null;
      return {
        for (final e in jsonDecode(r.body) as List)
          if (e is Map && e['code'] is String && e['name'] is String)
            (e['code'] as String).toUpperCase(): e['name'] as String,
      };
    } catch (_) {
      return null;
    }
  }

  /// Nom de [value] si c'est un code connu, sinon [value] tel quel.
  String of(String value) {
    final v = value.trim();
    if (!_code.hasMatch(v)) return value;
    return _names[v.toUpperCase()] ?? value;
  }
}

/// Raccourci: `countryName('NL')` → « Pays-Bas » (langue de l'app).
String countryName(String value) => CountryNames.instance.of(value);
