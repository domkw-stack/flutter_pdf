import 'dart:io';
import 'dart:math' as math;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dxf_parser.dart';

class DxfConverterService {
  static Future<File> convertDxfToPdf({
    required File dxfFile,
    String? outputFileName,
    void Function(double progress)? onProgress,
  }) async {
    onProgress?.call(0.1);

    final content = await dxfFile.readAsString();
    onProgress?.call(0.3);

    final doc = DxfParser.parse(content);
    onProgress?.call(0.5);

    if (doc.entities.isEmpty) {
      throw Exception('الملف لا يحتوي على كيانات قابلة للرسم');
    }

    final pdf = pw.Document(
      title: outputFileName ?? dxfFile.path.split('/').last,
    );

    // A4 landscape إذا كان العرض أكبر من الطول
    final dxfW = doc.width;
    final dxfH = doc.height;
    final isLandscape = dxfW > dxfH;
    final pageFormat = isLandscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;

    const pagePadding = 32.0;
    final pageW = pageFormat.availableWidth - pagePadding * 2;
    final pageH = pageFormat.availableHeight - pagePadding * 2;

    // حساب نسبة التحجيم مع الحفاظ على النسبة
    final scaleX = pageW / dxfW;
    final scaleY = pageH / dxfH;
    final scale = math.min(scaleX, scaleY);

    onProgress?.call(0.6);

    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(pagePadding),
        build: (pw.Context context) {
          return pw.Stack(
            children: [
              // خلفية بيضاء مع إطار
              pw.Positioned.fill(
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    color: PdfColors.white,
                    border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
                  ),
                ),
              ),
              // عنوان الملف
              pw.Positioned(
                top: 4,
                right: 4,
                child: pw.Text(
                  outputFileName ?? dxfFile.path.split('/').last,
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
                ),
              ),
              // الرسم
              pw.Center(
                child: pw.CustomPaint(
                  size: PdfPoint(dxfW * scale, dxfH * scale),
                  painter: (canvas, size) {
                    _renderEntities(
                      canvas: canvas,
                      doc: doc,
                      scale: scale,
                      offsetX: -doc.minX * scale,
                      offsetY: -doc.minY * scale,
                      canvasH: size.y,
                    );
                  },
                ),
              ),
              // معلومات في الأسفل
              pw.Positioned(
                bottom: 2,
                left: 4,
                child: pw.Text(
                  'DXF • ${doc.entities.length} كيان • ${dxfW.toStringAsFixed(1)} × ${dxfH.toStringAsFixed(1)}',
                  style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey500),
                ),
              ),
            ],
          );
        },
      ),
    );

    onProgress?.call(0.9);

    final outputDir = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final pdfDir = Directory('${outputDir.path}/PDFs');
    if (!await pdfDir.exists()) await pdfDir.create(recursive: true);

    final safeName = (outputFileName?.isEmpty ?? true)
        ? dxfFile.path.split('/').last.replaceAll('.dxf', '')
        : outputFileName!;

    final outFile = File('${pdfDir.path}/$safeName.pdf');
    await outFile.writeAsBytes(await pdf.save());

    onProgress?.call(1.0);
    return outFile;
  }

  /// تحويل لون DXF إلى PdfColor
  static PdfColor _dxfColor(int code) {
    const colorTable = {
      1: PdfColors.red,
      2: PdfColors.yellow,
      3: PdfColors.green,
      4: PdfColors.cyan,
      5: PdfColors.blue,
      6: PdfColors.purple,
      7: PdfColors.black,
    };
    return colorTable[code % 8] ?? PdfColors.black;
  }

  static void _renderEntities({
    required PdfGraphics canvas,
    required DxfDocument doc,
    required double scale,
    required double offsetX,
    required double offsetY,
    required double canvasH,
  }) {
    // DXF: Y محور للأعلى — PDF: Y محور للأسفل → نعكس Y
    double tx(double x) => x * scale + offsetX;
    double ty(double y) => canvasH - (y * scale + offsetY);

    for (final entity in doc.entities) {
      final color = entity is DxfLine
          ? _dxfColor(entity.color)
          : entity is DxfCircle
              ? _dxfColor(entity.color)
              : entity is DxfArc
                  ? _dxfColor(entity.color)
                  : entity is DxfPolyline
                      ? _dxfColor(entity.color)
                      : entity is DxfEllipse
                          ? _dxfColor(entity.color)
                          : entity is DxfSpline
                              ? _dxfColor(entity.color)
                              : PdfColors.black;

      canvas
        ..setStrokeColor(color)
        ..setFillColor(color)
        ..setLineWidth(0.4);

      if (entity is DxfLine) {
        canvas
          ..moveTo(tx(entity.x1), ty(entity.y1))
          ..lineTo(tx(entity.x2), ty(entity.y2))
          ..strokePath();
      } else if (entity is DxfCircle) {
        final r = entity.radius * scale;
        canvas
          ..drawEllipse(tx(entity.cx), ty(entity.cy), r, r)
          ..strokePath();
      } else if (entity is DxfArc) {
        _drawArc(canvas, tx(entity.cx), ty(entity.cy),
            entity.radius * scale, entity.startAngle, entity.endAngle);
      } else if (entity is DxfEllipse) {
        final majorLen = math.sqrt(entity.majorX * entity.majorX + entity.majorY * entity.majorY);
        final rx = majorLen * scale;
        final ry = rx * entity.ratio;
        canvas
          ..drawEllipse(tx(entity.cx), ty(entity.cy), rx, ry)
          ..strokePath();
      } else if (entity is DxfPolyline && entity.vertices.isNotEmpty) {
        canvas.moveTo(tx(entity.vertices[0][0]), ty(entity.vertices[0][1]));
        for (int j = 1; j < entity.vertices.length; j++) {
          canvas.lineTo(tx(entity.vertices[j][0]), ty(entity.vertices[j][1]));
        }
        if (entity.isClosed) {
          canvas.lineTo(tx(entity.vertices[0][0]), ty(entity.vertices[0][1]));
        }
        canvas.strokePath();
      } else if (entity is DxfSpline && entity.controlPoints.length >= 2) {
        // رسم Spline كخطوط متصلة
        canvas.moveTo(tx(entity.controlPoints[0][0]), ty(entity.controlPoints[0][1]));
        for (int j = 1; j < entity.controlPoints.length; j++) {
          canvas.lineTo(tx(entity.controlPoints[j][0]), ty(entity.controlPoints[j][1]));
        }
        canvas.strokePath();
      } else if (entity is DxfText) {
        final fontSize = math.max(entity.height * scale, 4.0).clamp(4.0, 18.0);
        canvas
          ..setFillColor(PdfColors.black)
          ..drawString(
            PdfFont.helvetica(canvas.document),
            fontSize,
            entity.text.length > 80 ? '${entity.text.substring(0, 80)}...' : entity.text,
            tx(entity.x),
            ty(entity.y),
          );
      }
    }
  }

  /// رسم قوس
  static void _drawArc(PdfGraphics canvas, double cx, double cy, double r,
      double startDeg, double endDeg) {
    // DXF زوايا بالدرجات عكس عقارب الساعة — PDF عكس
    final startRad = (startDeg * math.pi / 180);
    final endRad = (endDeg * math.pi / 180);

    final steps = 36;
    double angleDiff = endDeg - startDeg;
    if (angleDiff < 0) angleDiff += 360;
    final step = angleDiff / steps;

    canvas.moveTo(
      cx + r * math.cos(startRad),
      cy + r * math.sin(startRad),
    );

    for (int k = 1; k <= steps; k++) {
      final angle = (startDeg + step * k) * math.pi / 180;
      canvas.lineTo(cx + r * math.cos(angle), cy + r * math.sin(angle));
    }
    canvas.strokePath();
  }
}
