import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:lumen/application/exams/load_exam_attempts_overview_use_case.dart';
import 'package:lumen/domain/entities/academic.dart';
import 'package:lumen/domain/entities/exam.dart';
import 'package:lumen/domain/repositories/school_repository.dart';

/// FR-RS-08: renders one printable result slip per student whose result
/// has been released for [exam] - a result still awaiting release
/// ([ExamResult.isReleased] false) is skipped, since a printed slip would
/// otherwise leak a score the release policy has deliberately withheld.
class BuildResultSlipsPdfUseCase {
  BuildResultSlipsPdfUseCase({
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
    required Exam exam,
    required Subject subject,
    required SchoolClass schoolClass,
    required List<ExamAttemptOverview> overviews,
  }) async {
    final school = await _schools.getSchool();
    final doc = pw.Document(
      theme: _regularFont == null
          ? null
          : pw.ThemeData.withFont(base: _regularFont, bold: _boldFont ?? _regularFont),
    );
    var printed = 0;

    for (final overview in overviews) {
      final result = overview.result;
      if (result == null || !result.isReleased) continue;
      printed++;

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
                pw.Text('Result slip', style: const pw.TextStyle(fontSize: 10)),
                pw.Divider(),
                pw.Text(
                  overview.student.user.fullName,
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  '${overview.student.profile.examNumber} - ${schoolClass.name}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.SizedBox(height: 6),
                pw.Text('${exam.title} - ${subject.name}', style: const pw.TextStyle(fontSize: 10)),
                pw.SizedBox(height: 10),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    _field('Score', '${result.score}/${result.maxScore}'),
                    _field('Grade', result.grade),
                    _field('Result', result.isPass ? 'PASS' : 'FAIL'),
                  ],
                ),
                pw.Spacer(),
                if (result.remark != null)
                  pw.Text(result.remark!, style: const pw.TextStyle(fontSize: 9)),
              ],
            ),
          ),
        ),
      );
    }
    if (printed == 0) {
      doc.addPage(
        pw.Page(
          build: (context) => pw.Center(
            child: pw.Text('No released results to print yet.', style: const pw.TextStyle(fontSize: 14)),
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
          pw.Text(value, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        ],
      );
}
