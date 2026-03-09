import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/pdf_settings.dart';
import '../services/pdf_service.dart';
import '../services/document_scanner_service.dart';
import '../widgets/image_grid.dart';
import '../widgets/settings_sheet.dart';
import 'result_screen.dart';
import 'camera_screen.dart';
import 'word_to_pdf_screen.dart';
import 'dxf_to_pdf_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();
  PdfSettings _settings = const PdfSettings();
  bool _isConverting = false;
  double _progress = 0.0;
  final TextEditingController _fileNameController =
      TextEditingController(text: 'مستند');

  @override
  void dispose() {
    _fileNameController.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      await Permission.storage.request();
    }
  }

  Future<void> _openCamera() async {
    await _requestPermissions();
    if (!mounted) return;
    final result = await Navigator.push<File>(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const CameraScreen(),
        transitionsBuilder: (_, animation, __, child) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.05),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
    if (result != null) {
      setState(() => _selectedImages.add(result));
      _showSuccess('تمت إضافة الصورة ✓');
    }
  }

  Future<void> _scanDocument() async {
    try {
      final scannedFiles = await DocumentScannerService.scanDocument(
        pageLimit: 20,
        galleryImportAllowed: true,
      );
      if (scannedFiles != null && scannedFiles.isNotEmpty) {
        setState(() => _selectedImages.addAll(scannedFiles));
        _showSuccess('تم مسح ${scannedFiles.length} صفحة ✓');
      }
    } catch (e) {
      _showError('تعذّر تشغيل الماسح');
    }
  }

  Future<void> _pickImages() async {
    await _requestPermissions();
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 100);
      if (images.isNotEmpty) {
        setState(() => _selectedImages.addAll(images.map((e) => File(e.path))));
        _showSuccess('تمت إضافة ${images.length} صورة ✓');
      }
    } catch (e) {
      _showError('فشل في اختيار الصور');
    }
  }

  Future<void> _convertToPdf() async {
    if (_selectedImages.isEmpty) {
      _showError('أضف صورة واحدة على الأقل');
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _isConverting = true;
      _progress = 0.0;
    });
    try {
      final pdfFile = await PdfService.convertImagesToPdf(
        images: _selectedImages,
        settings: _settings,
        fileName: _fileNameController.text.trim().isEmpty
            ? 'مستند'
            : _fileNameController.text.trim(),
        onProgress: (p) => setState(() => _progress = p),
      );
      if (!mounted) return;
      setState(() => _isConverting = false);
      HapticFeedback.heavyImpact();
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => ResultScreen(pdfFile: pdfFile),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } catch (e) {
      setState(() => _isConverting = false);
      _showError('فشل في التحويل');
    }
  }

  void _removeImage(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedImages.removeAt(index));
  }

  void _reorderImages(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final image = _selectedImages.removeAt(oldIndex);
      _selectedImages.insert(newIndex, image);
    });
  }

  void _showSuccess(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Text(msg, style: const TextStyle(fontWeight: FontWeight.w600)),
      ]),
      backgroundColor: const Color(0xFF00C896),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      duration: const Duration(seconds: 2),
    ));
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Icon(Icons.error_outline_rounded, color: Colors.white, size: 18),
        const SizedBox(width: 8),
        Text(msg),
      ]),
      backgroundColor: const Color(0xFFE53935),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D12),
        body: Column(
          children: [
            _buildHeader(),
            _buildFileNameField(),
            Expanded(
              child: _selectedImages.isEmpty
                  ? _buildEmptyState()
                  : _buildImageGrid(),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF16162A), Color(0xFF1A1A30)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C6FFF), Color(0xFF4FC3F7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7C6FFF).withOpacity(0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(Icons.picture_as_pdf_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('محوّل الصور إلى PDF',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      )),
                  Text(
                    _selectedImages.isEmpty
                        ? 'ابدأ بإضافة صور'
                        : '${_selectedImages.length} صورة • اسحب لإعادة الترتيب',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.45),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _IconBtn(
                icon: Icons.tune_rounded,
                onTap: _openSettings,
              ),
              const SizedBox(width: 8),
              _IconBtn(
                icon: Icons.description_rounded,
                color: const Color(0xFF4A90D9),
                onTap: () => Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, animation, __) =>
                        const WordToPdfScreen(),
                    transitionsBuilder: (_, animation, __, child) =>
                        FadeTransition(opacity: animation, child: child),
                    transitionDuration: const Duration(milliseconds: 350),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _IconBtn(
                icon: Icons.architecture_rounded,
                color: const Color(0xFFFF9800),
                onTap: () => Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (_, animation, __) => const DxfToPdfScreen(),
                    transitionsBuilder: (_, animation, __, child) =>
                        FadeTransition(opacity: animation, child: child),
                    transitionDuration: const Duration(milliseconds: 350),
                  ),
                ),
              ),
              if (_selectedImages.isNotEmpty) ...[
                const SizedBox(width: 8),
                _IconBtn(
                  icon: Icons.delete_sweep_outlined,
                  color: const Color(0xFFFF5252),
                  onTap: _confirmClearAll,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFileNameField() {
    return Container(
      color: const Color(0xFF16162A),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: const Color(0xFF7C6FFF).withOpacity(0.25),
          ),
        ),
        child: TextField(
          controller: _fileNameController,
          textDirection: TextDirection.rtl,
          style: const TextStyle(color: Colors.white, fontSize: 13.5),
          decoration: InputDecoration(
            hintText: 'اسم ملف PDF',
            hintStyle:
                TextStyle(color: Colors.white.withOpacity(0.25), fontSize: 13.5),
            prefixIcon: Icon(Icons.drive_file_rename_outline_rounded,
                color: const Color(0xFF7C6FFF).withOpacity(0.6), size: 19),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      color: const Color(0xFF0D0D12),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      const Color(0xFF7C6FFF).withOpacity(0.12),
                      Colors.transparent,
                    ]),
                  ),
                ),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF7C6FFF).withOpacity(0.1),
                    border: Border.all(
                      color: const Color(0xFF7C6FFF).withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.add_photo_alternate_rounded,
                    size: 36,
                    color: const Color(0xFF7C6FFF).withOpacity(0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text('لا توجد صور',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                )),
            const SizedBox(height: 8),
            Text(
              'اختر طريقة لإضافة صورك',
              style: TextStyle(
                color: Colors.white.withOpacity(0.38),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _EmptyActionBtn(
                  icon: Icons.camera_alt_rounded,
                  label: 'كاميرا',
                  colors: const [Color(0xFF7C6FFF), Color(0xFF4FC3F7)],
                  onTap: _openCamera,
                ),
                const SizedBox(width: 10),
                _EmptyActionBtn(
                  icon: Icons.photo_library_rounded,
                  label: 'المعرض',
                  colors: const [Color(0xFFFF6B9D), Color(0xFFFFB347)],
                  onTap: _pickImages,
                ),
                const SizedBox(width: 10),
                _EmptyActionBtn(
                  icon: Icons.document_scanner_rounded,
                  label: 'مسح',
                  colors: const [Color(0xFF00C896), Color(0xFF4FC3F7)],
                  onTap: _scanDocument,
                ),
                const SizedBox(width: 10),
                _EmptyActionBtn(
                  icon: Icons.description_rounded,
                  label: 'Word',
                  colors: const [Color(0xFF4A90D9), Color(0xFF7C6FFF)],
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, a, __) => const WordToPdfScreen(),
                      transitionsBuilder: (_, a, __, child) =>
                          FadeTransition(opacity: a, child: child),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _EmptyActionBtn(
                  icon: Icons.architecture_rounded,
                  label: 'DXF',
                  colors: const [Color(0xFFFF9800), Color(0xFFFFEB3B)],
                  onTap: () => Navigator.push(
                    context,
                    PageRouteBuilder(
                      pageBuilder: (_, a, __) => const DxfToPdfScreen(),
                      transitionsBuilder: (_, a, __, child) =>
                          FadeTransition(opacity: a, child: child),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid() {
    return Container(
      color: const Color(0xFF0D0D12),
      child: ImageGrid(
        images: _selectedImages,
        onRemove: _removeImage,
        onReorder: _reorderImages,
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16162A),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_isConverting) ...[
                Row(
                  children: [
                    Text('جارٍ التحويل...',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.5), fontSize: 11)),
                    const Spacer(),
                    Text('${(_progress * 100).toInt()}%',
                        style: const TextStyle(
                          color: Color(0xFF7C6FFF),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        )),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.white.withOpacity(0.06),
                    valueColor:
                        const AlwaysStoppedAnimation(Color(0xFF7C6FFF)),
                    minHeight: 3,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  _BarBtn(
                    icon: Icons.camera_alt_rounded,
                    label: 'كاميرا',
                    color: const Color(0xFF7C6FFF),
                    onTap: _isConverting ? null : _openCamera,
                  ),
                  const SizedBox(width: 8),
                  _BarBtn(
                    icon: Icons.document_scanner_rounded,
                    label: 'مسح',
                    color: const Color(0xFF00C896),
                    onTap: _isConverting ? null : _scanDocument,
                  ),
                  const SizedBox(width: 8),
                  _BarBtn(
                    icon: Icons.photo_library_rounded,
                    label: 'معرض',
                    color: const Color(0xFFFF6B9D),
                    onTap: _isConverting ? null : _pickImages,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: GestureDetector(
                      onTap: _isConverting ? null : _convertToPdf,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: _isConverting
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFF7C6FFF),
                                    Color(0xFF4FC3F7)
                                  ],
                                  begin: Alignment.centerRight,
                                  end: Alignment.centerLeft,
                                ),
                          color: _isConverting
                              ? Colors.white.withOpacity(0.07)
                              : null,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: _isConverting
                              ? []
                              : [
                                  BoxShadow(
                                    color: const Color(0xFF7C6FFF)
                                        .withOpacity(0.45),
                                    blurRadius: 18,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: _isConverting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white38,
                                  ),
                                )
                              : const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.picture_as_pdf_rounded,
                                        color: Colors.white, size: 20),
                                    SizedBox(width: 7),
                                    Text('تحويل PDF',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          letterSpacing: 0.2,
                                        )),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SettingsSheet(
        settings: _settings,
        onChanged: (s) => setState(() => _settings = s),
      ),
    );
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1E1E32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('مسح الكل',
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800)),
          content: Text('هل تريد إزالة جميع الصور المختارة؟',
              style: TextStyle(color: Colors.white.withOpacity(0.55))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('إلغاء',
                  style: TextStyle(color: Colors.white.withOpacity(0.4))),
            ),
            TextButton(
              onPressed: () {
                setState(() => _selectedImages.clear());
                Navigator.pop(context);
              },
              child: const Text('مسح',
                  style: TextStyle(
                      color: Color(0xFFFF5252), fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reusable Widgets ───────────────────────────────────────────────────────

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  const _IconBtn({
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: color.withOpacity(0.18)),
          ),
          child: Icon(icon, color: color.withOpacity(0.75), size: 18),
        ),
      );
}

class _EmptyActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;
  const _EmptyActionBtn({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 88,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: colors),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: colors.first.withOpacity(0.35),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  )),
            ],
          ),
        ),
      );
}

class _BarBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;
  const _BarBtn({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          opacity: onTap == null ? 0.3 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.22)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(height: 2),
                Text(label,
                    style: TextStyle(
                      color: color,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    )),
              ],
            ),
          ),
        ),
      );
}
