import 'package:flutter/material.dart';
import '../models/pdf_settings.dart';

class SettingsSheet extends StatefulWidget {
  final PdfSettings settings;
  final void Function(PdfSettings) onChanged;

  const SettingsSheet({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late PdfSettings _current;

  @override
  void initState() {
    super.initState();
    _current = widget.settings;
  }

  void _update(PdfSettings s) {
    setState(() => _current = s);
    widget.onChanged(s);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF16162A),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: DraggableScrollableSheet(
          initialChildSize: 0.62,
          maxChildSize: 0.88,
          minChildSize: 0.4,
          expand: false,
          builder: (_, controller) => SingleChildScrollView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Title
                Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C6FFF), Color(0xFF4FC3F7)],
                        ),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(Icons.tune_rounded,
                          color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 12),
                    const Text('إعدادات PDF',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        )),
                  ],
                ),

                const SizedBox(height: 24),

                // Page size
                _SectionTitle('حجم الصفحة'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: PageSize.values.map((size) {
                    final selected = _current.pageSize == size;
                    return GestureDetector(
                      onTap: () => _update(_current.copyWith(pageSize: size)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: selected
                              ? const LinearGradient(
                                  colors: [Color(0xFF7C6FFF), Color(0xFF4FC3F7)],
                                )
                              : null,
                          color: selected ? null : Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : Colors.white.withOpacity(0.1),
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF7C6FFF).withOpacity(0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ]
                              : [],
                        ),
                        child: Text(
                          _pageSizeName(size),
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Image quality
                _SectionTitle('جودة الصورة'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.image_outlined,
                        color: Colors.white.withOpacity(0.3), size: 18),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: const Color(0xFF7C6FFF),
                          inactiveTrackColor: Colors.white.withOpacity(0.1),
                          thumbColor: Colors.white,
                          overlayColor:
                              const Color(0xFF7C6FFF).withOpacity(0.2),
                          thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 7),
                          trackHeight: 3,
                        ),
                        child: Slider(
                          value: _current.imageQuality.toDouble(),
                          min: 30,
                          max: 100,
                          divisions: 7,
                          onChanged: (v) =>
                              _update(_current.copyWith(imageQuality: v.toInt())),
                        ),
                      ),
                    ),
                    Icon(Icons.image_rounded,
                        color: Colors.white.withOpacity(0.3), size: 22),
                  ],
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C6FFF).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_current.imageQuality}%',
                      style: const TextStyle(
                        color: Color(0xFF7C6FFF),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Margin
                _SectionTitle('هوامش الصفحة'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text('صفر',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 11)),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: const Color(0xFF00C896),
                          inactiveTrackColor: Colors.white.withOpacity(0.1),
                          thumbColor: Colors.white,
                          overlayColor:
                              const Color(0xFF00C896).withOpacity(0.2),
                          thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 7),
                          trackHeight: 3,
                        ),
                        child: Slider(
                          value: _current.margin,
                          min: 0,
                          max: 60,
                          divisions: 6,
                          onChanged: (v) =>
                              _update(_current.copyWith(margin: v)),
                        ),
                      ),
                    ),
                    Text('كبير',
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.3),
                            fontSize: 11)),
                  ],
                ),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF00C896).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_current.margin.toInt()} pt',
                      style: const TextStyle(
                        color: Color(0xFF00C896),
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Fit to page toggle
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withOpacity(0.07)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFB347).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.fit_screen_rounded,
                            color: Color(0xFFFFB347), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('ملاءمة الصورة للصفحة',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                )),
                            Text('تكبير/تصغير تلقائي',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.35),
                                  fontSize: 11,
                                )),
                          ],
                        ),
                      ),
                      Switch(
                        value: _current.fitToPage,
                        onChanged: (v) =>
                            _update(_current.copyWith(fitToPage: v)),
                        activeColor: const Color(0xFF7C6FFF),
                        activeTrackColor:
                            const Color(0xFF7C6FFF).withOpacity(0.3),
                        inactiveThumbColor: Colors.white38,
                        inactiveTrackColor: Colors.white12,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Done button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7C6FFF), Color(0xFF4FC3F7)],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF7C6FFF).withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text('حفظ الإعدادات',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          )),
                    ),
                  ),
                ),

                SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _pageSizeName(PageSize size) {
    switch (size) {
      case PageSize.a4: return 'A4';
      case PageSize.a3: return 'A3';
      case PageSize.letter: return 'Letter';
      case PageSize.legal: return 'Legal';
      case PageSize.auto: return 'تلقائي';
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
      style: TextStyle(
        color: Colors.white.withOpacity(0.45),
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
      ));
}
