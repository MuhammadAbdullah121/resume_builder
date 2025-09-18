import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/resume_provider.dart';
import '../services/ai_rating_service.dart';
import 'resume_editor_screen.dart';

class SpellCheckScreen extends StatefulWidget {
  const SpellCheckScreen({super.key});

  @override
  State<SpellCheckScreen> createState() => _SpellCheckScreenState();
}

class _SpellCheckScreenState extends State<SpellCheckScreen> {
  bool _isLoading = false;
  Map<String, dynamic> _results = {};
  String _debugInfo = '';

  @override
  void initState() {
    super.initState();
    _runSpellCheck();
  }

  Future<void> _runSpellCheck() async {
    setState(() {
      _isLoading = true;
      _debugInfo = 'Running spell check...';
    });

    try {
      final provider = Provider.of<ResumeProvider>(context, listen: false);
      final data = await AIRatingService.checkSpelling(provider.resumeData);

      setState(() {
        _results = _convertToStringMap(data);
        _isLoading = false;
        _debugInfo =
        'Spell check completed. Errors found: ${(_results['corrections'] as Map?)?.length ?? 0}';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _results = {
          'corrections': <String, String>{},
          'suggestions': ['Error running spell check: $e'],
          'error': true
        };
        _debugInfo = 'Error: $e';
      });
    }
  }

  Map<String, dynamic> _convertToStringMap(Map<dynamic, dynamic> dynamicMap) {
    final Map<String, dynamic> result = {};
    dynamicMap.forEach((key, value) {
      if (key is String) {
        if (value is Map<dynamic, dynamic>) {
          final Map<String, dynamic> convertedMap = {};
          value.forEach((innerKey, innerValue) {
            if (innerKey is String) {
              convertedMap[innerKey] = innerValue.toString();
            }
          });
          result[key] = convertedMap;
        } else if (value is List<dynamic>) {
          result[key] = value.map((item) => item.toString()).toList();
        } else {
          result[key] = value.toString();
        }
      }
    });
    return result;
  }

  void _applyCorrections() {
    final provider = Provider.of<ResumeProvider>(context, listen: false);
    final corrections =
        _results['corrections'] as Map<String, dynamic>? ?? {};

    if (corrections.isNotEmpty) {
      final newData = provider.resumeData.copyWith(
        summary: _replaceAll(provider.resumeData.summary, corrections),
        title: _replaceAll(provider.resumeData.title, corrections),
      );

      provider.updateResumeData(newData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Spelling corrections applied!")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ResumeEditorScreen()),
      );
    }
  }

  String _replaceAll(String text, Map<String, dynamic> corrections) {
    String result = text;
    corrections.forEach((key, value) {
      result = result.replaceAll(key, value.toString());
    });
    return result;
  }

  List<TextSpan> _buildHighlightedText(
      String text, Map<String, String> corrections) {
    List<TextSpan> spans = [];
    int start = 0;

    while (start < text.length) {
      int nearestIndex = text.length;
      String? nearestKey;

      for (var key in corrections.keys) {
        final index = text.indexOf(key, start);
        if (index >= 0 && index < nearestIndex) {
          nearestIndex = index;
          nearestKey = key;
        }
      }

      if (nearestKey == null) {
        spans.add(TextSpan(
            text: text.substring(start),
            style: const TextStyle(fontSize: 18, color: Colors.black)));
        break;
      }

      if (nearestIndex > start) {
        spans.add(TextSpan(
            text: text.substring(start, nearestIndex),
            style: const TextStyle(fontSize: 18, color: Colors.black)));
      }

      spans.add(TextSpan(
        text: nearestKey,
        style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            decoration: TextDecoration.underline),
      ));

      start = nearestIndex + nearestKey.length;
    }

    return spans;
  }

  List<TextSpan> _buildCorrectedText(
      String text, Map<String, String> corrections) {
    List<TextSpan> spans = [];
    int start = 0;

    while (start < text.length) {
      int nearestIndex = text.length;
      String? nearestKey;

      for (var key in corrections.keys) {
        final index = text.indexOf(key, start);
        if (index >= 0 && index < nearestIndex) {
          nearestIndex = index;
          nearestKey = key;
        }
      }

      if (nearestKey == null) {
        spans.add(TextSpan(
            text: text.substring(start),
            style: const TextStyle(fontSize: 18, color: Colors.black)));
        break;
      }

      if (nearestIndex > start) {
        spans.add(TextSpan(
            text: text.substring(start, nearestIndex),
            style: const TextStyle(fontSize: 18, color: Colors.black)));
      }

      spans.add(TextSpan(
        text: corrections[nearestKey] ?? nearestKey,
        style: const TextStyle(
            color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18),
      ));

      start = nearestIndex + nearestKey.length;
    }

    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final corrections =
        (_results['corrections'] as Map?)?.cast<String, String>() ?? {};

    return Scaffold(
      appBar: AppBar(
        title: const Text("Spell Checker"),
        toolbarHeight: 60,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 30),
            onPressed: _runSpellCheck,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  // Original CV
                  Expanded(
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SingleChildScrollView(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.black),
                              children: _buildHighlightedText(
                                  Provider.of<ResumeProvider>(context)
                                      .resumeData
                                      .summary,
                                  corrections),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Corrected CV
                  Expanded(
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SingleChildScrollView(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                  fontSize: 18, color: Colors.black),
                              children: _buildCorrectedText(
                                  Provider.of<ResumeProvider>(context)
                                      .resumeData
                                      .summary,
                                  corrections),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed:
                    corrections.isEmpty ? null : _applyCorrections,
                    icon: const Icon(Icons.check, size: 28),
                    label: const Text(
                      "Apply Changes",
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: corrections.isEmpty
                        ? null
                        : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FeedbackScreen(
                              suggestions: (_results['suggestions']
                              as List?)
                                  ?.cast<String>() ??
                                  []),
                        ),
                      );
                    },
                    icon: const Icon(Icons.feedback, size: 28),
                    label: const Text(
                      "Get AI Feedback",
                      style: TextStyle(fontSize: 18),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      side: const BorderSide(width: 2, color: Colors.blue),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class FeedbackScreen extends StatelessWidget {
  final List<String> suggestions;
  const FeedbackScreen({super.key, required this.suggestions});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Feedback"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading:
              const Icon(Icons.lightbulb_outline, color: Colors.lightBlueAccent),
              title: Text(
                suggestions[index],
                style: const TextStyle(fontSize: 16),
              ),
            ),
          );
        },
      ),
    );
  }
}
