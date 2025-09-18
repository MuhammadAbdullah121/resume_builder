import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/project.dart';

import '../models/resume_data.dart';

class Template2 extends StatelessWidget {
  final ResumeData resumeData;

  const Template2({super.key, required this.resumeData});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with side bar style
          Container(
            color: Colors.grey[900],
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resumeData.name.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  resumeData.title,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[300],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          // Two-column layout
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column (30%)
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Contact Information
                      _buildSectionTitle('CONTACT'),
                      const SizedBox(height: 16),
                      if (resumeData.phone.isNotEmpty) _buildContactItem(
                        Icons.phone, resumeData.phone,
                      ),
                      if (resumeData.email.isNotEmpty) _buildContactItem(
                        Icons.email, resumeData.email,
                        onTap: () => launchUrl(Uri.parse('mailto:${resumeData.email}')),
                      ),
                      if (resumeData.linkedin.isNotEmpty) _buildContactItem(
                        Icons.link, 'LinkedIn',
                        onTap: () => launchUrl(Uri.parse(resumeData.linkedin)),
                      ),
                      if (resumeData.github.isNotEmpty) _buildContactItem(
                        Icons.code, 'GitHub',
                        onTap: () => launchUrl(Uri.parse(resumeData.github)),
                      ),

                      const SizedBox(height: 24),

                      // Skills
                      if (resumeData.skills.isNotEmpty) ...[
                        _buildSectionTitle('SKILLS'),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: resumeData.skills.map((skill) => Chip(
                            label: Text(
                              skill.name,
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: Colors.grey[800],
                            labelStyle: const TextStyle(color: Colors.white),
                          )).toList(),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 24),

                // Right column (70%)
                Expanded(
                  flex: 7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Summary
                      if (resumeData.summary.isNotEmpty) ...[
                        _buildSectionTitle('PROFILE'),
                        const SizedBox(height: 16),
                        Text(
                          resumeData.summary,
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Colors.grey[700],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Education
                      if (resumeData.degree.isNotEmpty) ...[
                        _buildSectionTitle('EDUCATION'),
                        const SizedBox(height: 16),
                        _buildEducationItem(),
                        const SizedBox(height: 24),
                      ],

                      // Projects
                      if (resumeData.projects.isNotEmpty) ...[
                        _buildSectionTitle('PROJECTS'),
                        const SizedBox(height: 16),
                        ...resumeData.projects.map((project) =>
                            _buildProjectItem(context, project)
                        ).toList(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String text, {VoidCallback? onTap}) {
    return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                child: Text(
                  text,
                  style: TextStyle(
                    color: onTap != null ? Colors.blue : Colors.grey[700],
                    decoration: onTap != null ? TextDecoration.underline : null,
                  ),
                ),
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildEducationItem() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          resumeData.degree,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${resumeData.university}${resumeData.graduationYear.isNotEmpty ? ', ${resumeData.graduationYear}' : ''}',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildProjectItem(BuildContext context, Project project) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            project.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            project.description,
            style: TextStyle(
              height: 1.4,
              color: Colors.grey[700],
            ),
          ),
          if (project.link.isNotEmpty) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => launchUrl(Uri.parse(project.link)),
              child: Text(
                project.link,
                style: TextStyle(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}