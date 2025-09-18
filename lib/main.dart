import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resume_builder/providers/resume_provider.dart';
import 'package:resume_builder/screens/template_selection_screen.dart';
import 'package:resume_builder/themes/app_themes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ResumeProvider()..loadFromPrefs(),
      child: Consumer<ResumeProvider>(
        builder: (context, provider, child) {
          return MaterialApp(
            title: 'Resume Builder Pro',
            theme: provider.isDarkMode
                ? AppThemes.darkTheme
                : AppThemes.lightTheme,
            home: const TemplateSelectionScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}