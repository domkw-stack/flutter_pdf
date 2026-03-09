enum PageSize { a4, a3, letter, legal, auto }

class PdfSettings {
  final PageSize pageSize;
  final double margin;
  final int imageQuality;
  final bool fitToPage;

  const PdfSettings({
    this.pageSize = PageSize.a4,
    this.margin = 20.0,
    this.imageQuality = 85,
    this.fitToPage = true,
  });

  PdfSettings copyWith({
    PageSize? pageSize,
    double? margin,
    int? imageQuality,
    bool? fitToPage,
  }) {
    return PdfSettings(
      pageSize: pageSize ?? this.pageSize,
      margin: margin ?? this.margin,
      imageQuality: imageQuality ?? this.imageQuality,
      fitToPage: fitToPage ?? this.fitToPage,
    );
  }

  String get pageSizeLabel {
    switch (pageSize) {
      case PageSize.a4:
        return 'A4';
      case PageSize.a3:
        return 'A3';
      case PageSize.letter:
        return 'Letter';
      case PageSize.legal:
        return 'Legal';
      case PageSize.auto:
        return 'تلقائي';
    }
  }
}
