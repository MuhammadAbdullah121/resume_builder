import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/project.dart';

import '../models/resume_data.dart';

class Template1 extends StatelessWidget {
  final ResumeData resumeData;

  const Template1({super.key, required this.resumeData});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                Text(
                  resumeData.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  resumeData.title,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Summary
          if (resumeData.summary.isNotEmpty) _buildSection(
            context,
            title: 'Summary',
            child: Text(
              resumeData.summary,
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.8),
              ),
            ),
          ),

          // Contact Information
          _buildSection(
            context,
            title: 'Contact',
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                if (resumeData.phone.isNotEmpty) _buildContactItem(
                  context,
                  icon: Icons.phone,
                  text: resumeData.phone,
                ),
                if (resumeData.email.isNotEmpty) _buildContactItem(
                  context,
                  icon: Icons.email,
                  text: resumeData.email,
                  onTap: () => launchUrl(Uri.parse('mailto:${resumeData.email}')),
                ),
                if (resumeData.linkedin.isNotEmpty) _buildContactItem(
                  context,
                  icon: Icons.link,
                  text: 'LinkedIn',
                  onTap: () => launchUrl(Uri.parse(resumeData.linkedin)),
                ),
                if (resumeData.github.isNotEmpty) _buildContactItem(
                  context,
                  icon: Icons.code,
                  text: 'GitHub',
                  onTap: () => launchUrl(Uri.parse(resumeData.github)),
                ),
              ],
            ),
          ),

          // Education
          if (resumeData.degree.isNotEmpty) _buildSection(
            context,
            title: 'Education',
            child: Column(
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
                  '${resumeData.university}${resumeData.graduationYear.isNotEmpty ? ' (${resumeData.graduationYear})' : ''}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),

          // Skills
          if (resumeData.skills.isNotEmpty) _buildSection(
            context,
            title: 'Skills',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: resumeData.skills.map((skill) => Chip(
                label: Text(skill.name),
                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              )).toList(),
            ),
          ),

          // Projects
          if (resumeData.projects.isNotEmpty) _buildSection(
            context,
            title: 'Projects',
            child: Column(
              children: resumeData.projects.map((project) => _buildProjectItem(context, project)).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildContactItem(BuildContext context, {required IconData icon, required String text, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Theme.of(context).primaryColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: onTap != null
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).textTheme.bodyLarge?.color,
              decoration: onTap != null ? TextDecoration.underline : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectItem(BuildContext context, Project project) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.7),
              ),
            ),
            if (project.link.isNotEmpty) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => launchUrl(Uri.parse(project.link)),
                child: Text(
                  project.link,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}