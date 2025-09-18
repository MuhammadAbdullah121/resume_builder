import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/project.dart';
import '../models/skill.dart';
import '../models/resume_data.dart';

class ResumeProvider with ChangeNotifier {
  ResumeData _resumeData = ResumeData();
  bool _isDarkMode = false;
  int _selectedTemplate = 0;

  ResumeData get resumeData => _resumeData;
  bool get isDarkMode => _isDarkMode;
  int get selectedTemplate => _selectedTemplate;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _saveToPrefs();
    notifyListeners();
  }

  void setTemplate(int templateIndex) {
    _selectedTemplate = templateIndex;
    _saveToPrefs();
    notifyListeners();
  }

  void updateResumeData(ResumeData newData) {
    _resumeData = newData;
    _saveToPrefs();
    notifyListeners();
  }

  void applyCorrections(Map<String, dynamic> corrections) {
    // Apply spelling corrections to the resume data
    if (corrections.isNotEmpty) {
      String correctedSummary = _resumeData.summary;
      String correctedTitle = _resumeData.title;

      corrections.forEach((incorrect, correct) {
        correctedSummary = correctedSummary.replaceAll(incorrect, correct);
        correctedTitle = correctedTitle.replaceAll(incorrect, correct);
      });

      _resumeData = ResumeData(
        name: _resumeData.name,
        title: correctedTitle,
        summary: correctedSummary,
        phone: _resumeData.phone,
        email: _resumeData.email,
        linkedin: _resumeData.linkedin,
        github: _resumeData.github,
        degree: _resumeData.degree,
        university: _resumeData.university,
        graduationYear: _resumeData.graduationYear,
        skills: _resumeData.skills,
        projects: _resumeData.projects,
      );

      _saveToPrefs();
      notifyListeners();
    }
  }

  void addSkill(String skillName) {
    _resumeData.skills.add(Skill(name: skillName));
    _saveToPrefs();
    notifyListeners();
  }

  void removeSkill(int index) {
    _resumeData.skills.removeAt(index);
    _saveToPrefs();
    notifyListeners();
  }

  void addProject(Project project) {
    _resumeData.projects.add(project);
    _saveToPrefs();
    notifyListeners();
  }

  void removeProject(int index) {
    _resumeData.projects.removeAt(index);
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('resumeData');
    final isDarkMode = prefs.getBool('isDarkMode') ?? false;
    final templateIndex = prefs.getInt('selectedTemplate') ?? 0;

    if (jsonString != null) {
      final jsonData = Map<String, dynamic>.from(json.decode(jsonString));
      _resumeData = ResumeData.fromJson(jsonData);
    }

    _isDarkMode = isDarkMode;
    _selectedTemplate = templateIndex;
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(_resumeData.toJson());
    await prefs.setString('resumeData', jsonString);
    await prefs.setBool('isDarkMode', _isDarkMode);
    await prefs.setInt('selectedTemplate', _selectedTemplate);
  }
}