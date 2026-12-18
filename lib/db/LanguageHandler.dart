import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hiro_app/items/BlockType.dart';
import 'package:hiro_app/items/Days.dart';
import 'package:hiro_app/items/TargetType.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageHandler extends ChangeNotifier {
  LanguageHandler._();
  static final LanguageHandler instance = LanguageHandler._();

  static const _languageDirPath = 'assets/language/';
  static const _languageKey = 'selected_language';
  static const _baseLanguage = 'fr';

  String lang = _baseLanguage;
  Map<String, dynamic> _texts = {};

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    lang = prefs.getString(_languageKey) ?? _baseLanguage;
    await _loadTexts();
  }

  Future<void> setLanguage(String language) async {
    if (language == lang) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
    lang = language;
    await _loadTexts();
    notifyListeners();
  }

  Future<void> _loadTexts() async {
    final content = await rootBundle.loadString('$_languageDirPath$lang.json');
    _texts = jsonDecode(content) as Map<String, dynamic>;
  }

  String text(String key) => (_texts[key] as String?) ?? key;

  String getDayName(Day d) {
    switch (_baseLanguage){
      case "fr":
        return d.fr_name;
      case "eng":
      return d.eng_name;
      default:
        return d.eng_name;
    }
  }

  String getTargetName(TargetType t) {
    switch (t){
      case TargetType.website:
        return text("website");
      case TargetType.application:
        return text("application");
    }
  }

  String getBlockTypeName(Blocktype b) {
    switch (b){
      case Blocktype.total:
        return text('block_type_total');
      case Blocktype.temp:
        return text('block_type_temp');
      case Blocktype.priority:
        return text('block_type_week');
    }
  }
}