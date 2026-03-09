import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import '../models/pdf_settings.dart';

class PdfService {
  /// تحويل قائمة صور إلى ملف PDF
  static Future<File> convertImagesToPdf({
    required List<File> images,
    required PdfSettings settings,
    required String fileName,
    void Function(double progress)? onProgress,
  }) async {
    final pdf = pw.Document(
      author: 'محول الصور إلى PDF',
      title: fileName,
    );

    for (int i = 0; i < images.length; i++) {
      onProgress?.call(i / images.length);

      final imageFile = images[i];
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        imageFile.absolute.path,
        quality: settings.imageQuality,
      );

      if (compressedBytes == null) continue;

      final image = pw.MemoryImage(compressedBytes);

      pdf.addPage(
        pw.Page(
          pageFormat: _getPageFormat(settings.pageSize),
          margin: pw.EdgeInsets.all(settings.margin),
          build: (pw.Context context) {
            return pw.Center(
              child: settings.fitToPage
                  ? pw.Image(image, fit: pw.BoxFit.contain)
                  : pw.Image(image),
            );
          },
        ),
      );
    }

    onProgress?.call(1.0);

    // حفظ الملف
    final outputDir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final pdfDir = Directory('${outputDir.path}/PDFs');
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeFileName = fileName.isEmpty ? 'document_$timestamp' : fileName;
    final outputFile = File('${pdfDir.path}/$safeFileName.pdf');

    final pdfBytes = await pdf.save();
    await outputFile.writeAsBytes(pdfBytes);

    return outputFile;
  }

  static PdfPageFormat _getPageFormat(PageSize size) {
    switch (size) {
      case PageSize.a4:
        return PdfPageFormat.a4;
      case PageSize.a3:
        return PdfPageFormat.a3;
      case PageSize.letter:
        return PdfPageFormat.letter;
      case PageSize.legal:
        return PdfPageFormat.legal;
      case PageSize.auto:
        return PdfPageFormat.a4;
    }
  }
}
