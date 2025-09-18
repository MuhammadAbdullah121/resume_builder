import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_saver/file_saver.dart';

import '../providers/resume_provider.dart';
import '../services/ai_rating_service.dart';
import '../services/pdf_service.dart';
import '../widgets/template_1.dart';
import '../widgets/template_2.dart';
import '../widgets/template_3.dart';

class ResumePreviewScreen extends StatefulWidget {
  const ResumePreviewScreen({super.key});

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  int _selectedTemplate = 0;
  bool _isLoadingAI = false;
  Map<String, dynamic> _aiRating = {};

  Future<void> _generatePDF(BuildContext context) async {
    final provider = Provider.of<ResumeProvider>(context, listen: false);
    final result = await PDFService.generateResumePDF(
      provider.resumeData,
      _selectedTemplate,
    );

    if (result['success'] == true) {
      if (kIsWeb) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Downloading PDF...')),
        );
        return;
      }

      final String? path = result['path'] as String?;
      if (path != null && path.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF saved to $path')),
        );
        return;
      }

      final bytes = result['bytes'];
      if (bytes != null) {
        await FileSaver.instance.saveFile(
          name: "${provider.resumeData.name}_Resume",
          bytes: bytes,
          fileExtension: "pdf",
          mimeType: MimeType.pdf,
        );
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('PDF saved.')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save PDF: ${result['error']}')),
      );
    }
  }

  Future<void> _getAIRating() async {
    setState(() => _isLoadingAI = true);
    final provider = Provider.of<ResumeProvider>(context, listen: false);
    final rating = await AIRatingService.getResumeRating(provider.resumeData);
    setState(() {
      _aiRating = rating;
      _isLoadingAI = false;
    });
  }

  Widget _buildTemplatePreview() {
    final provider = Provider.of<ResumeProvider>(context);
    switch (_selectedTemplate) {
      case 0:
        return Template1(resumeData: provider.resumeData);
      case 1:
        return Template2(resumeData: provider.resumeData);
      case 2:
        return Template3(resumeData: provider.resumeData);
      default:
        return Template1(resumeData: provider.resumeData);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: () => _generatePDF(context),
            tooltip: 'Generate PDF',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Template Selection
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _TemplateOption(
                      index: 0,
                      selected: _selectedTemplate == 0,
                      onSelect: () => setState(() => _selectedTemplate = 0),
                      label: 'Modern',
                    ),
                    _TemplateOption(
                      index: 1,
                      selected: _selectedTemplate == 1,
                      onSelect: () => setState(() => _selectedTemplate = 1),
                      label: 'Classic',
                    ),
                    _TemplateOption(
                      index: 2,
                      selected: _selectedTemplate == 2,
                      onSelect: () => setState(() => _selectedTemplate = 2),
                      label: 'Creative',
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // AI Feedback
                if (_aiRating.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: _buildAIRatingSection(),
                  ),

                // Template Preview
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  child: _buildTemplatePreview(),
                ),

                // AI Rating Button
                ElevatedButton.icon(
                  onPressed: _isLoadingAI ? null : _getAIRating,
                  icon: _isLoadingAI
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                      : const Icon(Icons.auto_awesome),
                  label: Text(_isLoadingAI ? 'Analyzing...' : 'Get AI Feedback'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAIRatingSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(
                'AI Rating: ${_aiRating['rating']}/10',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_aiRating['feedback'] != null)
            Text(
              _aiRating['feedback'],
              textAlign: TextAlign.center,
            ),
          if (_aiRating['improvements'] != null) ...[
            const SizedBox(height: 8),
            const Text(
              'Suggestions:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            ...(_aiRating['improvements'] as List).map(
                  (s) => Padding(
                padding: const EdgeInsets.only(left: 8.0, top: 4),
                child: Text('• $s', textAlign: TextAlign.center),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TemplateOption extends StatelessWidget {
  final int index;
  final bool selected;
  final VoidCallback onSelect;
  final String label;

  const _TemplateOption({
    required this.index,
    required this.selected,
    required this.onSelect,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).primaryColor,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Theme.of(context).primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
