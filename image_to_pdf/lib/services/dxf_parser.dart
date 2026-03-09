import 'dart:math' as math;

/// كيانات DXF المدعومة
abstract class DxfEntity {}

class DxfLine extends DxfEntity {
  final double x1, y1, x2, y2;
  final String layer;
  final int color;
  DxfLine({required this.x1, required this.y1, required this.x2, required this.y2, this.layer = '0', this.color = 7});
}

class DxfCircle extends DxfEntity {
  final double cx, cy, radius;
  final String layer;
  final int color;
  DxfCircle({required this.cx, required this.cy, required this.radius, this.layer = '0', this.color = 7});
}

class DxfArc extends DxfEntity {
  final double cx, cy, radius, startAngle, endAngle;
  final String layer;
  final int color;
  DxfArc({required this.cx, required this.cy, required this.radius, required this.startAngle, required this.endAngle, this.layer = '0', this.color = 7});
}

class DxfPolyline extends DxfEntity {
  final List<List<double>> vertices;
  final bool isClosed;
  final String layer;
  final int color;
  DxfPolyline({required this.vertices, this.isClosed = false, this.layer = '0', this.color = 7});
}

class DxfText extends DxfEntity {
  final double x, y, height;
  final String text;
  final String layer;
  DxfText({required this.x, required this.y, required this.height, required this.text, this.layer = '0'});
}

class DxfEllipse extends DxfEntity {
  final double cx, cy, majorX, majorY, ratio, startAngle, endAngle;
  final String layer;
  final int color;
  DxfEllipse({required this.cx, required this.cy, required this.majorX, required this.majorY, required this.ratio, required this.startAngle, required this.endAngle, this.layer = '0', this.color = 7});
}

class DxfSpline extends DxfEntity {
  final List<List<double>> controlPoints;
  final String layer;
  final int color;
  DxfSpline({required this.controlPoints, this.layer = '0', this.color = 7});
}

/// نتيجة Parse للـ DXF
class DxfDocument {
  final List<DxfEntity> entities;
  final double minX, minY, maxX, maxY;

  DxfDocument({
    required this.entities,
    required this.minX,
    required this.minY,
    required this.maxX,
    required this.maxY,
  });

  double get width => maxX - minX;
  double get height => maxY - minY;
}

/// محلل ملفات DXF
class DxfParser {
  static DxfDocument parse(String content) {
    final lines = content.split('\n').map((l) => l.trim()).toList();
    final entities = <DxfEntity>[];

    int i = 0;

    // انتقل إلى قسم ENTITIES
    while (i < lines.length) {
      if (lines[i] == '0' && i + 1 < lines.length && lines[i + 1] == 'SECTION') {
        i += 2;
        if (i + 1 < lines.length && lines[i] == '2' && lines[i + 1] == 'ENTITIES') {
          i += 2;
          break;
        }
      }
      i++;
    }

    // اقرأ الكيانات
    while (i < lines.length) {
      if (lines[i] != '0') { i++; continue; }
      i++;
      if (i >= lines.length) break;

      final entityType = lines[i].trim().toUpperCase();
      i++;

      if (entityType == 'ENDSEC' || entityType == 'EOF') break;

      final props = <int, List<String>>{};

      // اقرأ خصائص الكيان
      while (i < lines.length) {
        final codeStr = lines[i].trim();
        final code = int.tryParse(codeStr);
        if (code == null) { i++; continue; }
        if (code == 0) break; // كيان جديد
        i++;
        if (i >= lines.length) break;
        final value = lines[i].trim();
        props[code] = [...(props[code] ?? []), value];
        i++;
      }

      final entity = _parseEntity(entityType, props);
      if (entity != null) entities.add(entity);
    }

    // احسب bounding box
    var minX = double.maxFinite, minY = double.maxFinite;
    var maxX = -double.maxFinite, maxY = -double.maxFinite;

    for (final e in entities) {
      final bounds = _getBounds(e);
      if (bounds != null) {
        minX = math.min(minX, bounds[0]);
        minY = math.min(minY, bounds[1]);
        maxX = math.max(maxX, bounds[2]);
        maxY = math.max(maxY, bounds[3]);
      }
    }

    if (minX == double.maxFinite) { minX = 0; minY = 0; maxX = 100; maxY = 100; }

    // أضف هامش بسيط
    final margin = math.max((maxX - minX), (maxY - minY)) * 0.05;
    return DxfDocument(
      entities: entities,
      minX: minX - margin,
      minY: minY - margin,
      maxX: maxX + margin,
      maxY: maxY + margin,
    );
  }

  static DxfEntity? _parseEntity(String type, Map<int, List<String>> p) {
    double d(int code, [double def = 0]) =>
        double.tryParse(p[code]?.first ?? '') ?? def;
    String s(int code, [String def = '']) => p[code]?.first ?? def;
    int c(int code, [int def = 7]) => int.tryParse(p[code]?.first ?? '') ?? def;

    switch (type) {
      case 'LINE':
        return DxfLine(x1: d(10), y1: d(20), x2: d(11), y2: d(21), layer: s(8), color: c(62));
      case 'CIRCLE':
        return DxfCircle(cx: d(10), cy: d(20), radius: d(40), layer: s(8), color: c(62));
      case 'ARC':
        return DxfArc(cx: d(10), cy: d(20), radius: d(40), startAngle: d(50), endAngle: d(51), layer: s(8), color: c(62));
      case 'ELLIPSE':
        return DxfEllipse(cx: d(10), cy: d(20), majorX: d(11), majorY: d(21), ratio: d(40, 1.0), startAngle: d(41), endAngle: d(42, math.pi * 2), layer: s(8), color: c(62));
      case 'TEXT':
      case 'MTEXT':
        final text = s(1).replaceAll(RegExp(r'\\[A-Za-z][^;]*;'), '');
        if (text.isEmpty) return null;
        return DxfText(x: d(10), y: d(20), height: d(40, 2.5), text: text, layer: s(8));
      case 'LWPOLYLINE':
        final xs = p[10]?.map((v) => double.tryParse(v) ?? 0.0).toList() ?? [];
        final ys = p[20]?.map((v) => double.tryParse(v) ?? 0.0).toList() ?? [];
        final verts = <List<double>>[];
        for (int j = 0; j < xs.length && j < ys.length; j++) {
          verts.add([xs[j], ys[j]]);
        }
        if (verts.isEmpty) return null;
        final flags = int.tryParse(p[70]?.first ?? '0') ?? 0;
        return DxfPolyline(vertices: verts, isClosed: (flags & 1) != 0, layer: s(8), color: c(62));
      case 'SPLINE':
        final xs = p[10]?.map((v) => double.tryParse(v) ?? 0.0).toList() ?? [];
        final ys = p[20]?.map((v) => double.tryParse(v) ?? 0.0).toList() ?? [];
        final verts = <List<double>>[];
        for (int j = 0; j < xs.length && j < ys.length; j++) {
          verts.add([xs[j], ys[j]]);
        }
        if (verts.isEmpty) return null;
        return DxfSpline(controlPoints: verts, layer: s(8), color: c(62));
      default:
        return null;
    }
  }

  static List<double>? _getBounds(DxfEntity e) {
    if (e is DxfLine) return [math.min(e.x1, e.x2), math.min(e.y1, e.y2), math.max(e.x1, e.x2), math.max(e.y1, e.y2)];
    if (e is DxfCircle) return [e.cx - e.radius, e.cy - e.radius, e.cx + e.radius, e.cy + e.radius];
    if (e is DxfArc) return [e.cx - e.radius, e.cy - e.radius, e.cx + e.radius, e.cy + e.radius];
    if (e is DxfEllipse) {
      final majorLen = math.sqrt(e.majorX * e.majorX + e.majorY * e.majorY);
      return [e.cx - majorLen, e.cy - majorLen, e.cx + majorLen, e.cy + majorLen];
    }
    if (e is DxfPolyline && e.vertices.isNotEmpty) {
      final xs = e.vertices.map((v) => v[0]);
      final ys = e.vertices.map((v) => v[1]);
      return [xs.reduce(math.min), ys.reduce(math.min), xs.reduce(math.max), ys.reduce(math.max)];
    }
    if (e is DxfSpline && e.controlPoints.isNotEmpty) {
      final xs = e.controlPoints.map((v) => v[0]);
      final ys = e.controlPoints.map((v) => v[1]);
      return [xs.reduce(math.min), ys.reduce(math.min), xs.reduce(math.max), ys.reduce(math.max)];
    }
    if (e is DxfText) return [e.x, e.y, e.x + e.text.length * e.height * 0.6, e.y + e.height];
    return null;
  }
}
