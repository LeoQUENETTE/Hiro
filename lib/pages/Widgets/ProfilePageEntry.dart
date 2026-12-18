// ProfileEntry.dart
import 'package:flutter/widgets.dart';

class ProfileEntry {
  final String label;
  final Widget Function(BuildContext) builder;
  const ProfileEntry(this.label, this.builder);
}