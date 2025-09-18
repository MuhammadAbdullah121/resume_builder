import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/resume_data.dart';

class AIRatingService {
  static const String apiKey = "AIzaSyBc-y96uLX0HRndSbSXOt9Lwbxp0W-ZBo8";

  static const String model = "gemini-1.5-flash"; // fast + cheap

  /// Get both AI Rating + Spell Check
  static Future<Map<String, dynamic>> getResumeAnalysis(ResumeData resumeData) async {
    final rating = await getResumeRating(resumeData);
    final spell = await checkSpelling(resumeData);

    return {
      "rating": rating["rating"],
      "feedback": rating["feedback"],
      "improvements": rating["improvements"],
      "corrections": spell["corrections"],
      "suggestions": spell["suggestions"],
      "error": (rating["error"] == true || spell["error"] == true),
    };
  }

  static Future<Map<String, dynamic>> getResumeRating(ResumeData resumeData) async {
    try {
      final prompt = '''
Analyze this resume and provide a rating out of 10 with constructive feedback.

RESUME DATA:
Name: ${resumeData.name}
Title: ${resumeData.title}
Summary: ${resumeData.summary}
Education: ${resumeData.degree} at ${resumeData.university} (${resumeData.graduationYear})
Skills: ${resumeData.skills.map((s) => s.name).join(', ')}
Projects: ${resumeData.projects.map((p) => '${p.title}: ${p.description}').join('; ')}

Return ONLY valid JSON:
{
  "rating": 8,
  "feedback": "Strong resume but could include more quantified results.",
  "improvements": ["Add metrics", "Use more action verbs"]
}
''';

      final response = await http.post(
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}],
          'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 800}
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        if (content != null) {
          final jsonStart = content.indexOf('{');
          final jsonEnd = content.lastIndexOf('}') + 1;
          if (jsonStart >= 0 && jsonEnd > jsonStart) {
            return Map<String, dynamic>.from(jsonDecode(content.substring(jsonStart, jsonEnd)));
          }
        }
      }
      return _fallbackRating(resumeData);
    } catch (_) {
      return _fallbackRating(resumeData);
    }
  }

  static Future<Map<String, dynamic>> checkSpelling(ResumeData resumeData) async {
    final prompt = '''
Check spelling/grammar in this resume and suggest corrections.

TEXT:
${resumeData.title}
${resumeData.summary}
${resumeData.projects.map((p) => '${p.title} - ${p.description}').join('\n')}

Return ONLY valid JSON:
{
  "corrections": {"wrng": "wrong"},
  "suggestions": ["Consider simplifying summary"]
}
''';

    try {
      final response = await http.post(
        Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}],
          'generationConfig': {'temperature': 0.2, 'maxOutputTokens': 500}
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['candidates']?[0]?['content']?['parts']?[0]?['text'];
        if (content != null) {
          final jsonStart = content.indexOf('{');
          final jsonEnd = content.lastIndexOf('}') + 1;
          if (jsonStart >= 0 && jsonEnd > jsonStart) {
            final result = jsonDecode(content.substring(jsonStart, jsonEnd));
            return {
              "corrections": Map<String, String>.from(result["corrections"] ?? {}),
              "suggestions": List<String>.from(result["suggestions"] ?? []),
            };
          }
        }
      }
      return _fallbackSpell();
    } catch (_) {
      return _fallbackSpell();
    }
  }

  // --- Helpers ---
  static Map<String, dynamic> _fallbackRating(ResumeData resumeData) {
    return {
      "rating": 6,
      "feedback": "Fallback: Couldn’t fetch AI rating.",
      "improvements": ["Add more details", "Highlight achievements"],
      "error": true
    };
  }

  static Map<String, dynamic> _fallbackSpell() {
    return {
      "corrections": {},
      "suggestions": ["Spell check unavailable."],
      "error": true
    };
  }
}
