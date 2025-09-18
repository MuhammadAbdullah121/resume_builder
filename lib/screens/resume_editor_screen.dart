import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resume_builder/models/project.dart';
import 'package:resume_builder/models/resume_data.dart';
import 'package:resume_builder/providers/resume_provider.dart';
import 'package:resume_builder/screens/resume_preview_screen.dart';
import 'package:resume_builder/screens/spell_check_screen.dart';
import 'package:resume_builder/widgets/section_card.dart';

class ResumeEditorScreen extends StatefulWidget {
  const ResumeEditorScreen({super.key});

  @override
  State<ResumeEditorScreen> createState() => _ResumeEditorScreenState();
}

class _ResumeEditorScreenState extends State<ResumeEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _linkedinController = TextEditingController();
  final _githubController = TextEditingController();
  final _degreeController = TextEditingController();
  final _universityController = TextEditingController();
  final _graduationYearController = TextEditingController();
  final _skillController = TextEditingController();
  final _projectTitleController = TextEditingController();
  final _projectDescController = TextEditingController();
  final _projectLinkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final provider = Provider.of<ResumeProvider>(context, listen: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameController.text = provider.resumeData.name;
      _titleController.text = provider.resumeData.title;
      _summaryController.text = provider.resumeData.summary;
      _phoneController.text = provider.resumeData.phone;
      _emailController.text = provider.resumeData.email;
      _linkedinController.text = provider.resumeData.linkedin;
      _githubController.text = provider.resumeData.github;
      _degreeController.text = provider.resumeData.degree;
      _universityController.text = provider.resumeData.university;
      _graduationYearController.text = provider.resumeData.graduationYear;
    });
  }

  void _saveData() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<ResumeProvider>(context, listen: false);
      final newData = ResumeData(
        name: _nameController.text,
        title: _titleController.text,
        summary: _summaryController.text,
        phone: _phoneController.text,
        email: _emailController.text,
        linkedin: _linkedinController.text,
        github: _githubController.text,
        degree: _degreeController.text,
        university: _universityController.text,
        graduationYear: _graduationYearController.text,
        skills: provider.resumeData.skills,
        projects: provider.resumeData.projects,
      );

      provider.updateResumeData(newData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resume saved successfully!')),
      );
    }
  }

  void _addSkill() {
    if (_skillController.text.isNotEmpty) {
      Provider.of<ResumeProvider>(context, listen: false).addSkill(_skillController.text);
      _skillController.clear();
    }
  }

  void _addProject() {
    if (_projectTitleController.text.isNotEmpty && _projectDescController.text.isNotEmpty) {
      final project = Project(
        title: _projectTitleController.text,
        description: _projectDescController.text,
        link: _projectLinkController.text,
      );
      Provider.of<ResumeProvider>(context, listen: false).addProject(project);
      _projectTitleController.clear();
      _projectDescController.clear();
      _projectLinkController.clear();
    }
  }

  // Validation methods
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  String? _validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your professional title';
    }
    if (value.length < 3) {
      return 'Title must be at least 3 characters';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Phone is optional
    }
    final phoneRegex = RegExp(r'^[0-9]{10,15}$');
    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[-\s()]'), ''))) {
      return 'Please enter a valid phone number (10-15 digits)';
    }
    return null;
  }

  String? _validateYear(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Year is optional
    }
    final yearRegex = RegExp(r'^(19|20)\d{2}$');
    if (!yearRegex.hasMatch(value)) {
      return 'Please enter a valid year (e.g., 2023)';
    }
    return null;
  }

  String? _validateURL(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }
    final urlRegex = RegExp(r'^(https?://)?([\w-]+\.)+[\w-]+(/[\w-./?%&=]*)?$');
    if (!urlRegex.hasMatch(value)) {
      return 'Please enter a valid URL';
    }
    return null;
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return 'Please enter your $fieldName';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final selectedTemplate = Provider.of<ResumeProvider>(context).selectedTemplate;
    final templateNames = ['Modern', 'Classic', 'Creative'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Build Your Resume'),
        actions: [
          Chip(
            label: Text(templateNames[selectedTemplate]),
            backgroundColor: Colors.blue.withOpacity(0.1),
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.spellcheck),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SpellCheckScreen()),
              );
            },
            tooltip: 'Check Spelling',
          ),
          IconButton(
            icon: const Icon(Icons.preview),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ResumePreviewScreen()),
              );
            },
            tooltip: 'Preview Resume',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // About Me Section
              SectionCard(
                title: 'Personal Information',
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name*',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: _validateName,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Professional Title*',
                      prefixIcon: Icon(Icons.work),
                    ),
                    validator: _validateTitle,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _summaryController,
                    decoration: const InputDecoration(
                      labelText: 'Professional Summary',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),

              // Contact Section
              SectionCard(
                title: 'Contact Information',
                children: [
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(Icons.phone),
                      hintText: 'e.g., 1234567890',
                    ),
                    validator: _validatePhone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email*',
                      hintText: 'your.email@example.com',
                      prefixIcon: Icon(Icons.email, color: Colors.grey.shade600),
                    ),
                    validator: _validateEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _linkedinController,
                    decoration: const InputDecoration(
                      labelText: 'LinkedIn URL',
                      prefixIcon: Icon(Icons.link),
                      hintText: 'https://linkedin.com/in/yourname',
                    ),
                    validator: _validateURL,
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _githubController,
                    decoration: const InputDecoration(
                      labelText: 'GitHub URL',
                      prefixIcon: Icon(Icons.code),
                      hintText: 'https://github.com/yourusername',
                    ),
                    validator: _validateURL,
                    keyboardType: TextInputType.url,
                  ),
                ],
              ),

              // Education Section
              SectionCard(
                title: 'Education',
                children: [
                  TextFormField(
                    controller: _degreeController,
                    decoration: const InputDecoration(
                      labelText: 'Degree/Certificate*',
                      prefixIcon: Icon(Icons.school),
                    ),
                    validator: (value) => _validateRequired(value, 'degree'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _universityController,
                    decoration: const InputDecoration(
                      labelText: 'Institution*',
                      prefixIcon: Icon(Icons.location_city),
                    ),
                    validator: (value) => _validateRequired(value, 'institution'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _graduationYearController,
                    decoration: const InputDecoration(
                      labelText: 'Graduation Year',
                      prefixIcon: Icon(Icons.calendar_today),
                      hintText: 'e.g., 2023',
                    ),
                    validator: _validateYear,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),

              // Skills Section
              SectionCard(
                title: 'Skills',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _skillController,
                          decoration: const InputDecoration(
                            labelText: 'Add Skill',
                            prefixIcon: Icon(Icons.add),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addSkill,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Consumer<ResumeProvider>(
                    builder: (context, provider, child) {
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: provider.resumeData.skills.asMap().entries.map((entry) {
                          return Chip(
                            label: Text(entry.value.name),
                            onDeleted: () => provider.removeSkill(entry.key),
                            deleteIcon: const Icon(Icons.close, size: 16),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),

              // Experience/Projects Section
              SectionCard(
                title: 'Experience & Projects',
                children: [
                  TextFormField(
                    controller: _projectTitleController,
                    decoration: const InputDecoration(
                      labelText: 'Position/Project Title*',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: (value) => _validateRequired(value, 'project title'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _projectDescController,
                    decoration: const InputDecoration(
                      labelText: 'Description*',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 3,
                    validator: (value) => _validateRequired(value, 'description'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _projectLinkController,
                    decoration: const InputDecoration(
                      labelText: 'Project Link (optional)',
                      prefixIcon: Icon(Icons.link),
                      hintText: 'https://example.com/project',
                    ),
                    validator: _validateURL,
                    keyboardType: TextInputType.url,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _addProject,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Experience/Project'),
                  ),
                  const SizedBox(height: 16),
                  Consumer<ResumeProvider>(
                    builder: (context, provider, child) {
                      return Column(
                        children: provider.resumeData.projects.asMap().entries.map((entry) {
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              title: Text(entry.value.title),
                              subtitle: Text(
                                entry.value.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => provider.removeProject(entry.key),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _saveData,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: Colors.blue,
                        ),
                        child: const Text('Save Resume', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _saveData();
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ResumePreviewScreen()),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: const BorderSide(color: Colors.blue),
                        ),
                        child: const Text('Preview', style: TextStyle(color: Colors.blue)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _summaryController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _linkedinController.dispose();
    _githubController.dispose();
    _degreeController.dispose();
    _universityController.dispose();
    _graduationYearController.dispose();
    _skillController.dispose();
    _projectTitleController.dispose();
    _projectDescController.dispose();
    _projectLinkController.dispose();
    super.dispose();
  }
}