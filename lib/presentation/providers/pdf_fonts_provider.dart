import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;

/// The font pair every generated PDF (login/result slips) renders with.
/// Roboto gives correct glyphs for accented French characters, unlike the
/// base14 Helvetica fallback - see [loadPdfFonts].
class PdfFonts {
  const PdfFonts({required this.regular, required this.bold});

  final pw.Font regular;
  final pw.Font bold;

  /// No Unicode support, but never fails - used only if a caller reads
  /// [pdfFontsProvider] before [loadPdfFonts] has overridden it in `main()`.
  factory PdfFonts.fallback() => PdfFonts(regular: pw.Font.helvetica(), bold: pw.Font.helveticaBold());
}

final pdfFontsProvider = Provider<PdfFonts>((ref) => PdfFonts.fallback());

/// Loads the bundled Roboto TTFs (the same family the app's own theme
/// uses, see [buildLumenTheme]) so French names and accented text render
/// correctly in generated PDFs, with no network fetch.
Future<PdfFonts> loadPdfFonts() async {
  final regularData = await rootBundle.load('assets/fonts/Roboto-Regular.ttf');
  final boldData = await rootBundle.load('assets/fonts/Roboto-Bold.ttf');
  return PdfFonts(regular: pw.Font.ttf(regularData), bold: pw.Font.ttf(boldData));
}
