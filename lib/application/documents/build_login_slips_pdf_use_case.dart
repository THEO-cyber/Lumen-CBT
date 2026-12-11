import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:lumen/domain/entities/student_account.dart';
import 'package:lumen/domain/repositories/school_repository.dart';

/// FR-AUTH-05: renders one printable slip per student, showing the exam
/// number they need to sign in - the only credential a student has,
/// whether it was just created at onboarding or regenerated for a new
/// exam sitting (FR-AUTH-04).
class BuildLoginSlipsPdfUseCase {
  BuildLoginSlipsPdfUseCase({
    required SchoolRepository schoolRepository,
    pw.Font? regularFont,
    pw.Font? boldFont,
  })  : _schools = schoolRepository,
        _regularFont = regularFont,
        _boldFont = boldFont;

  final SchoolRepository _schools;
  final pw.Font? _regularFont;
  final pw.Font? _boldFont;

  Future<Uint8List> call({
    required List<StudentAccount> students,
    required String className,
    String contextLabel = 'Exam login slip',
  }) async {
    final school = await _schools.getSchool();
    final doc = pw.Document(
      theme: _regularFont == null
          ? null
          : pw.ThemeData.withFont(base: _regularFont, bold: _boldFont ?? _regularFont),
    );

    for (final student in students) {
      doc.addPage(
        pw.Page(
          pageFormat: const PdfPageFormat(421, 298, marginAll: 24), // A6 landscape
          build: (context) => pw.Container(
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 1)),
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  school?.name ?? 'Lumen CBT',
                  style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(contextLabel, style: const pw.TextStyle(fontSize: 10)),
                pw.Divider(),
                pw.Text(student.user.fullName, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
                pw.Text('Class: $className', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 10),
                _field('Exam number', student.profile.examNumber),
                pw.Spacer(),
                pw.Text(
                  'Keep this slip private. This number will not work after your next sitting.',
                  style: const pw.TextStyle(fontSize: 8),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return doc.save();
  }

  pw.Widget _field(String label, String value) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9)),
          pw.Text(value, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
        ],
      );
}
