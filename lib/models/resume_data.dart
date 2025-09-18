import '../models/skill.dart';
import '../models/project.dart';

class ResumeData {
  String name;
  String title;
  String summary;
  String phone;
  String email;
  String linkedin;
  String github;
  String degree;
  String university;
  String graduationYear;
  List<Skill> skills;
  List<Project> projects;

  ResumeData({
    this.name = '',
    this.title = '',
    this.summary = '',
    this.phone = '',
    this.email = '',
    this.linkedin = '',
    this.github = '',
    this.degree = '',
    this.university = '',
    this.graduationYear = '',
    List<Skill>? skills,
    List<Project>? projects,
  })  : skills = skills ?? [],
        projects = projects ?? [];

  /// Create a copy with optional overrides (non-mutating).
  ResumeData copyWith({
    String? name,
    String? title,
    String? summary,
    String? phone,
    String? email,
    String? linkedin,
    String? github,
    String? degree,
    String? university,
    String? graduationYear,
    List<Skill>? skills,
    List<Project>? projects,
  }) {
    return ResumeData(
      name: name ?? this.name,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      linkedin: linkedin ?? this.linkedin,
      github: github ?? this.github,
      degree: degree ?? this.degree,
      university: university ?? this.university,
      graduationYear: graduationYear ?? this.graduationYear,
      skills: skills ?? List<Skill>.from(this.skills),
      projects: projects ?? List<Project>.from(this.projects),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'title': title,
    'summary': summary,
    'phone': phone,
    'email': email,
    'linkedin': linkedin,
    'github': github,
    'degree': degree,
    'university': university,
    'graduationYear': graduationYear,
    'skills': skills.map((skill) => skill.toJson()).toList(),
    'projects': projects.map((project) => project.toJson()).toList(),
  };

  factory ResumeData.fromJson(Map<String, dynamic> json) {
    return ResumeData(
      name: json['name'] ?? '',
      title: json['title'] ?? '',
      summary: json['summary'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      linkedin: json['linkedin'] ?? '',
      github: json['github'] ?? '',
      degree: json['degree'] ?? '',
      university: json['university'] ?? '',
      graduationYear: json['graduationYear'] ?? '',
      skills: (json['skills'] as List?)
          ?.map((skill) => Skill.fromJson(skill))
          .toList() ??
          [],
      projects: (json['projects'] as List?)
          ?.map((project) => Project.fromJson(project))
          .toList() ??
          [],
    );
  }
}
