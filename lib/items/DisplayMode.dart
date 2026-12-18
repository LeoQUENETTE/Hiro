import 'package:flutter/material.dart';

enum DisplayMode {
  group(0, Icons.menu_open),
  list(1, Icons.more_vert);
  final position;
  final icon;
  const DisplayMode(this.position, this.icon);

  static List<DisplayMode> allDisplays(){
    return [group, list];
  }
}