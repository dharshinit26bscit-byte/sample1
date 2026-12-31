import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Supported languages in Polliva.
enum AppLanguage {
  english('English', 'en'),
  tamil('தமிழ்', 'ta'),
  hindi('हिन्दी', 'hi'),
  spanish('Español', 'es');

  const AppLanguage(this.displayName, this.code);

  final String displayName;
  final String code;
}

/// Localized UI labels for Polliva's core navigation and sections.
class PollivaStrings {
  const PollivaStrings({
    required this.home,
    required this.explore,
    required this.map,
    required this.create,
    required this.profile,
    required this.tagline,
    required this.newPoll,
    required this.discoverPolls,
    required this.appearanceAndAccessibility,
  });

  final String home;
  final String explore;
  final String map;
  final String create;
  final String profile;
  final String tagline;
  final String newPoll;
  final String discoverPolls;
  final String appearanceAndAccessibility;

  static PollivaStrings of(AppLanguage lang) {
    return switch (lang) {
      AppLanguage.tamil => const PollivaStrings(
          home: 'முகப்பு',
          explore: 'ஆராய்',
          map: 'வரைபடம்',
          create: 'உருவாக்கு',
          profile: 'சுயவிவரம்',
          tagline: 'சமூக முடிவுகள்',
          newPoll: 'புதிய வாக்கெடுப்பு',
          discoverPolls: 'வாக்கெடுப்புகளைக் காண்க',
          appearanceAndAccessibility: 'தோற்றம் & அணுகல்தன்மை',
        ),
      AppLanguage.hindi => const PollivaStrings(
          home: 'होम',
          explore: 'एक्सप्लोर',
          map: 'मैप',
          create: 'बनाएं',
          profile: 'प्रोफ़ाइल',
          tagline: 'लाइव सामुदायिक निर्णय',
          newPoll: 'नया पोल',
          discoverPolls: 'पोल खोजें',
          appearanceAndAccessibility: 'थीम और सुगम्यता',
        ),
      AppLanguage.spanish => const PollivaStrings(
          home: 'Inicio',
          explore: 'Explorar',
          map: 'Mapa',
          create: 'Crear',
          profile: 'Perfil',
          tagline: 'Decisiones de la comunidad',
          newPoll: 'Nueva Encuesta',
          discoverPolls: 'Descubrir Encuestas',
          appearanceAndAccessibility: 'Apariencia y Accesibilidad',
        ),
      AppLanguage.english => const PollivaStrings(
          home: 'Home',
          explore: 'Explore',
          map: 'Map',
          create: 'Create',
          profile: 'Profile',
          tagline: 'Live community decisions',
          newPoll: 'New Poll',
          discoverPolls: 'Discover Polls',
          appearanceAndAccessibility: 'Appearance & Accessibility',
        ),
    };
  }
}

/// Manages Dark/Light theme mode, adjustable font scale, and multilingual settings.
class SettingsStore extends ChangeNotifier {
  static const _themeKey = 'polliva_theme_mode_v1';
  static const _fontKey = 'polliva_font_scale_v1';
  static const _langKey = 'polliva_language_v1';

  ThemeMode _themeMode = ThemeMode.light;
  double _fontScale = 1.0;
  AppLanguage _language = AppLanguage.english;

  ThemeMode get themeMode => _themeMode;
  double get fontScale => _fontScale;
  AppLanguage get language => _language;
  PollivaStrings get strings => PollivaStrings.of(_language);

  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIdx = prefs.getInt(_themeKey);
      if (themeIdx != null &&
          themeIdx >= 0 &&
          themeIdx < ThemeMode.values.length) {
        _themeMode = ThemeMode.values[themeIdx];
      }
      final savedScale = prefs.getDouble(_fontKey);
      if (savedScale != null) {
        _fontScale = savedScale.clamp(0.85, 1.30);
      }
      final langCode = prefs.getString(_langKey);
      if (langCode != null) {
        _language = AppLanguage.values.firstWhere(
          (l) => l.code == langCode,
          orElse: () => AppLanguage.english,
        );
      }
    } catch (_) {
      // Ignore storage errors in restricted environments.
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, mode.index);
    } catch (_) {}
  }

  Future<void> setFontScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.30);
    if (_fontScale == clamped) return;
    _fontScale = clamped;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_fontKey, clamped);
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_language == lang) return;
    _language = lang;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_langKey, lang.code);
    } catch (_) {}
  }
}
