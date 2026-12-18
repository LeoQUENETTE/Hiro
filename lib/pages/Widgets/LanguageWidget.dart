import 'dart:collection';

import 'package:flutter/material.dart';

enum LanguageWidget {

  france(universal_notation: 'fr', name : 'Français'),
  english(universal_notation: 'eng', name : 'English');

  final String universal_notation;
  final String name;

  const LanguageWidget({required this.universal_notation, required this.name});

  static final List<DropdownMenuEntry<String>> entries = UnmodifiableListView(
    values.map((LanguageWidget lw) => DropdownMenuEntry<String>(
        value: lw.universal_notation, //TODO Rajouter les logo des pays
        label: lw.name
    ))
  );
}