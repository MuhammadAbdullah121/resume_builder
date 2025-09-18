import 'dart:io' show File;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';
import '../models/resume_data.dart';

class PDFService {
  static Future<Map<String, dynamic>> generateResumePDF(
      ResumeData resumeData, int template) async {
    try {
      final pdf = pw.Document();

      switch (template) {
        case 0:
          _buildModernTemplate(pdf, resumeData);
          break;
        case 1:
          _buildClassicTemplate(pdf, resumeData);
          break;
        case 2:
          _buildCreativeTemplate(pdf, resumeData);
          break;
        default:
          _buildModernTemplate(pdf, resumeData);
      }

      final bytes = await pdf.save();

      // Save to local storage
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
          '${dir.path}/resume_${DateTime.now().millisecondsSinceEpoch}.pdf');
      await file.writeAsBytes(bytes);

      // Open file on mobile/desktop
      await OpenFile.open(file.path);

      return {'success': true, 'path': file.path};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  static void _buildModernTemplate(pw.Document pdf, ResumeData resumeData) {
    pdf.addPage(pw.Page(build: (pw.Context context) {
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(resumeData.name,
              style: pw.TextStyle(
                  fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.Text(resumeData.title, style: pw.TextStyle(fontSize: 16)),
          if (resumeData.summary.isNotEmpty) pw.Text(resumeData.summary),
        ],
      );
    }));
  }

  static void _buildClassicTemplate(pw.Document pdf, ResumeData resumeData) =>
      _buildModernTemplate(pdf, resumeData);

  static void _buildCreativeTemplate(pw.Document pdf, ResumeData resumeData) =>
      _buildModernTemplate(pdf, resumeData);
}
