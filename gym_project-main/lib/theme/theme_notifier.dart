import 'package:flutter/material.dart';

// Shared theme state: changing its value updates MaterialApp and its screens.
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);
