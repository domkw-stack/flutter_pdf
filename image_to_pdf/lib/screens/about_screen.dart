import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: const Color(0xFF0F0F14),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App hero card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFF252540)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF6C63FF), Color(0xFF4FC3F7)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF6C63FF).withOpacity(0.4),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.picture_as_pdf_rounded,
                          color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'محول الصور إلى PDF',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF6C63FF).withOpacity(0.3)),
                      ),
                      child: const Text(
                        'الإصدار 1.0.0',
                        style:
                            TextStyle(color: Color(0xFF6C63FF), fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'تطبيق سريع وسهل لتحويل صورك ووثائقك إلى ملفات PDF عالية الجودة',
                      style:
                          TextStyle(color: Color(0xFF5A5A7A), fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              _SectionTitle('المميزات'),
              const SizedBox(height: 12),

              _FeatureCard(
                icon: Icons.document_scanner_outlined,
                title: 'مسح ضوئي ذكي',
                desc: 'يستخدم Google ML Kit لكشف حواف الوثيقة تلقائياً وتصحيح المنظور',
                color: const Color(0xFF6C63FF),
              ),
              _FeatureCard(
                icon: Icons.photo_library_outlined,
                title: 'صور متعددة',
                desc: 'اختر عدة صور من المعرض أو الكاميرا دفعة واحدة',
                color: const Color(0xFF26C6DA),
              ),
              _FeatureCard(
                icon: Icons.drag_indicator_rounded,
                title: 'ترتيب بالسحب',
                desc: 'رتّب صفحات PDF بسهولة عبر السحب والإفلات',
                color: const Color(0xFF26A69A),
              ),
              _FeatureCard(
                icon: Icons.tune_rounded,
                title: 'إعدادات متقدمة',
                desc: 'تحكم في حجم الصفحة والهوامش وجودة الصورة',
                color: const Color(0xFFFF7043),
              ),
              _FeatureCard(
                icon: Icons.share_outlined,
                title: 'مشاركة فورية',
                desc: 'شارك ملف PDF مباشرة بعد إنشائه أو افتحه على الفور',
                color: const Color(0xFFAB47BC),
              ),

              const SizedBox(height: 24),
              _SectionTitle('أحجام الصفحات المدعومة'),
              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PageSizeChip('A4', '210 × 297 mm', const Color(0xFF6C63FF)),
                  _PageSizeChip('A3', '297 × 420 mm', const Color(0xFF26C6DA)),
                  _PageSizeChip('Letter', '8.5 × 11 in', const Color(0xFF26A69A)),
                  _PageSizeChip('Legal', '8.5 × 14 in', const Color(0xFFFF7043)),
                  _PageSizeChip('تلقائي', 'حسب الصورة', const Color(0xFFAB47BC)),
                ],
              ),

              const SizedBox(height: 24),
              _SectionTitle('كيفية الاستخدام'),
              const SizedBox(height: 12),

              _StepCard(step: '١', title: 'أضف الصور',
                  desc: 'استخدم زر المسح لتصوير وثيقة أو اختر من المعرض'),
              _StepCard(step: '٢', title: 'رتّب الصفحات',
                  desc: 'اسحب الصور لتغيير ترتيب الصفحات في PDF'),
              _StepCard(step: '٣', title: 'اضبط الإعدادات',
                  desc: 'اختر حجم الصفحة والجودة من أيقونة الإعدادات'),
              _StepCard(step: '٤', title: 'حوّل وشارك',
                  desc: 'اضغط تحويل PDF ثم افتحه أو شاركه مباشرة'),

              const SizedBox(height: 24),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFF252540)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.favorite_rounded,
                        color: Color(0xFFEF5350), size: 28),
                    SizedBox(height: 10),
                    Text('صُنع بكل محبة',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text('نتمنى أن يكون التطبيق مفيداً لك',
                        style:
                            TextStyle(color: Color(0xFF44446A), fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4FC3F7)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String desc;
  final Color color;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF13131E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E1E30)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(
                        color: Color(0xFF44446A), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageSizeChip extends StatelessWidget {
  final String size;
  final String dim;
  final Color color;

  const _PageSizeChip(this.size, this.dim, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(size,
              style: TextStyle(
                  color: color, fontSize: 13, fontWeight: FontWeight.w800)),
          Text(dim,
              style:
                  const TextStyle(color: Color(0xFF44446A), fontSize: 10)),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String step;
  final String title;
  final String desc;

  const _StepCard(
      {required this.step, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF13131E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E1E30)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4FC3F7)]),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Center(
              child: Text(step,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(
                        color: Color(0xFF44446A), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
