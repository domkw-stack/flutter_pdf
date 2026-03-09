import 'dart:io';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

class DocumentScannerService {
  static Future<List<File>?> scanDocument({
    int pageLimit = 10,
    bool galleryImportAllowed = true,
  }) async {
    // إعداد الماسح الضوئي
    final options = DocumentScannerOptions(
      // السماح باستيراد من المعرض أيضاً
      documentFormat: DocumentFormat.jpeg,
      mode: ScannerMode.full, // كشف الحواف + تصحيح المنظور + تحسين الصورة
      isGalleryImport: galleryImportAllowed,
      pageLimit: pageLimit,
    );

    final scanner = DocumentScanner(options: options);

    try {
      final result = await scanner.scanDocument();

      if (result.images.isEmpty) return null;

      // تحويل المسارات إلى ملفات
      return result.images.map((path) => File(path)).toList();
    } catch (e) {
      rethrow;
    } finally {
      scanner.close();
    }
  }
}
