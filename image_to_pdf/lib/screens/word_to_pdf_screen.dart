import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import '../services/word_converter_service.dart';
import 'result_screen.dart';

class WordToPdfScreen extends StatefulWidget {
  const WordToPdfScreen({super.key});

  @override
  State<WordToPdfScreen> createState() => _WordToPdfScreenState();
}

class _WordToPdfScreenState extends State<WordToPdfScreen> {
  File? _selectedFile;
  bool _isConverting = false;
  double _progress = 0.0;
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDocxFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['docx', 'doc'],
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final baseName = result.files.single.name
          .replaceAll('.docx', '')
          .replaceAll('.doc', '');
      setState(() {
        _selectedFile = file;
        _nameController.text = baseName;
      });
    }
  }

  Future<void> _convert() async {
    if (_selectedFile == null) {
      _showError('اختر ملف Word أولاً');
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _isConverting = true;
      _progress = 0.0;
    });
    try {
      final pdfFile = await WordConverterService.convertDocxToPdf(
        docxFile: _selectedFile!,
        outputFileName: _nameController.text.trim().isEmpty
            ? null
            : _nameController.text.trim(),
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
      _showError('فشل التحويل: تأكد أن الملف بصيغة .docx');
    }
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

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0D12),
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(
                              color: Colors.white.withOpacity(0.1)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white70, size: 16),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Word إلى PDF',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            )),
                        Text('تحويل ملفات .docx و .doc',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 11.5,
                            )),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Pick file area
                      GestureDetector(
                        onTap: _isConverting ? null : _pickDocxFile,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 36),
                          decoration: BoxDecoration(
                            color: _selectedFile != null
                                ? const Color(0xFF1E6B4A).withOpacity(0.15)
                                : Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _selectedFile != null
                                  ? const Color(0xFF00C896).withOpacity(0.4)
                                  : const Color(0xFF4A90D9).withOpacity(0.3),
                              width: 1.5,
                              style: _selectedFile == null
                                  ? BorderStyle.solid
                                  : BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: _selectedFile != null
                                        ? [
                                            const Color(0xFF00C896),
                                            const Color(0xFF4FC3F7)
                                          ]
                                        : [
                                            const Color(0xFF4A90D9),
                                            const Color(0xFF7C6FFF)
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (_selectedFile != null
                                              ? const Color(0xFF00C896)
                                              : const Color(0xFF4A90D9))
                                          .withOpacity(0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _selectedFile != null
                                      ? Icons.check_rounded
                                      : Icons.upload_file_rounded,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _selectedFile != null
                                    ? _selectedFile!.path.split('/').last
                                    : 'اضغط لاختيار ملف Word',
                                style: TextStyle(
                                  color: _selectedFile != null
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.6),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _selectedFile != null
                                    ? _formatSize(_selectedFile!.lengthSync())
                                    : '.docx • .doc',
                                style: TextStyle(
                                  color: _selectedFile != null
                                      ? const Color(0xFF00C896)
                                      : Colors.white.withOpacity(0.3),
                                  fontSize: 12,
                                  fontWeight: _selectedFile != null
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                              if (_selectedFile != null) ...[
                                const SizedBox(height: 12),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _selectedFile = null),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF5252)
                                          .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: const Color(0xFFFF5252)
                                            .withOpacity(0.3),
                                      ),
                                    ),
                                    child: const Text('تغيير الملف',
                                        style: TextStyle(
                                          color: Color(0xFFFF5252),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        )),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // File name field
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0xFF7C6FFF).withOpacity(0.25),
                          ),
                        ),
                        child: TextField(
                          controller: _nameController,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 13.5),
                          decoration: InputDecoration(
                            hintText: 'اسم ملف PDF الناتج',
                            hintStyle: TextStyle(
                                color: Colors.white.withOpacity(0.25),
                                fontSize: 13.5),
                            prefixIcon: Icon(
                                Icons.drive_file_rename_outline_rounded,
                                color: const Color(0xFF7C6FFF).withOpacity(0.6),
                                size: 19),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 15),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Info card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4A90D9).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF4A90D9).withOpacity(0.2),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                color: Color(0xFF4A90D9), size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('ملاحظة',
                                      style: TextStyle(
                                        color: Color(0xFF4A90D9),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      )),
                                  const SizedBox(height: 4),
                                  Text(
                                    'التحويل يحافظ على النص والفقرات.\nبعض التنسيقات المعقدة (جداول، صور) قد تظهر كنص فقط.',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.45),
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom convert button
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF16162A),
                  border: Border(
                    top: BorderSide(color: Colors.white.withOpacity(0.05)),
                  ),
                ),
                child: Column(
                  children: [
                    if (_isConverting) ...[
                      Row(
                        children: [
                          Text('جارٍ التحويل...',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.5),
                                  fontSize: 11)),
                          const Spacer(),
                          Text('${(_progress * 100).toInt()}%',
                              style: const TextStyle(
                                color: Color(0xFF4A90D9),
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
                          valueColor: const AlwaysStoppedAnimation(
                              Color(0xFF4A90D9)),
                          minHeight: 3,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    GestureDetector(
                      onTap: _isConverting ? null : _convert,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: double.infinity,
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: _isConverting
                              ? null
                              : const LinearGradient(
                                  colors: [
                                    Color(0xFF4A90D9),
                                    Color(0xFF7C6FFF)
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
                                    color: const Color(0xFF4A90D9)
                                        .withOpacity(0.4),
                                    blurRadius: 16,
                                    offset: const Offset(0, 5),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: _isConverting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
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
                                    SizedBox(width: 8),
                                    Text('تحويل إلى PDF',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        )),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
