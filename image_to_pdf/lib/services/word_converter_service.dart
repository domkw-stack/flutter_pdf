import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:docx_to_text/docx_to_text.dart';

class WordConverterService {
  /// تحويل ملف Word (.docx) إلى PDF
  static Future<File> convertDocxToPdf({
    required File docxFile,
    String? outputFileName,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0.1);

    // قراءة الملف
    final bytes = await docxFile.readAsBytes();
    onProgress?.call(0.3);

    // استخراج النص من الـ docx
    final text = docxToText(bytes);
    onProgress?.call(0.5);

    // تقسيم النص إلى فقرات
    final paragraphs = text
        .split('\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    // إنشاء PDF
    final pdf = pw.Document(
      title: outputFileName ?? docxFile.path.split('/').last,
    );

    // تقسيم الفقرات إلى صفحات (نحو 35 سطر لكل صفحة)
    const linesPerPage = 35;
    final pages = <List<String>>[];
    for (var i = 0; i < paragraphs.length; i += linesPerPage) {
      pages.add(paragraphs.sublist(
        i,
        i + linesPerPage > paragraphs.length
            ? paragraphs.length
            : i + linesPerPage,
      ));
    }

    if (pages.isEmpty) pages.add(['الملف فارغ أو لا يحتوي على نص']);

    onProgress?.call(0.6);

    for (int i = 0; i < pages.length; i++) {
      final pageLines = pages[i];
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header: اسم الملف في الصفحة الأولى
                if (i == 0) ...[
                  pw.Container(
                    padding: const pw.EdgeInsets.only(bottom: 12),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfColors.grey400,
                          width: 0.5,
                        ),
                      ),
                    ),
                    child: pw.Text(
                      outputFileName ??
                          docxFile.path
                              .split('/')
                              .last
                              .replaceAll('.docx', '')
                              .replaceAll('.doc', ''),
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.grey800,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 16),
                ],

                // محتوى الصفحة
                ...pageLines.map(
                  (line) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Text(
                      line,
                      style: const pw.TextStyle(
                        fontSize: 11,
                        color: PdfColors.black,
                        lineSpacing: 2,
                      ),
                    ),
                  ),
                ),

                // Page number
                pw.Spacer(),
                pw.Align(
                  alignment: pw.Alignment.centerRight,
                  child: pw.Text(
                    '${i + 1} / ${pages.length}',
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColors.grey500,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
      onProgress?.call(0.6 + (i / pages.length) * 0.35);
    }

    onProgress?.call(0.95);

    // حفظ الملف
    final outputDir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final pdfDir = Directory('${outputDir.path}/PDFs');
    if (!await pdfDir.exists()) await pdfDir.create(recursive: true);

    final safeName = (outputFileName?.isEmpty ?? true)
        ? docxFile.path
            .split('/')
            .last
            .replaceAll('.docx', '')
            .replaceAll('.doc', '')
        : outputFileName!;

    final outFile = File('${pdfDir.path}/$safeName.pdf');
    await outFile.writeAsBytes(await pdf.save());

    onProgress?.call(1.0);
    return outFile;
  }
}
