import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.watch<ThemeProvider>();
    return IconButton(
      tooltip: t.isDark ? 'Light mode' : 'Dark mode',
      icon: Icon(t.isDark ? Icons.light_mode : Icons.dark_mode),
      onPressed: t.toggle,
    );
  }
}
