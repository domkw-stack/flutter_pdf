# 📄 محول الصور إلى PDF - Flutter Android App

تطبيق Flutter متكامل لتحويل الصور إلى ملفات PDF على نظام Android.

---

## ✨ المميزات

- 🖼️ **اختيار صور متعددة** من معرض الصور أو الكاميرا
- 🔀 **إعادة ترتيب الصور** بالسحب والإفلات
- ⚙️ **إعدادات قابلة للتخصيص:**
  - حجم الصفحة: A4، A3، Letter، Legal، تلقائي
  - جودة الصورة (30% - 100%)
  - هوامش الصفحة
  - ملاءمة الصورة للصفحة
- 📊 شريط تقدم أثناء التحويل
- 📤 مشاركة ملف PDF مباشرة
- 📂 فتح الملف بعد الإنشاء
- 🌙 دعم الوضع الليلي (Dark Mode)
- 🔤 واجهة عربية كاملة

---

## 🚀 خطوات التثبيت والتشغيل

### المتطلبات
- Flutter SDK 3.10.0 أو أحدث
- Android Studio أو VS Code
- جهاز Android أو محاكي (API 21+)

### 1. استنساخ المشروع
```bash
# انسخ الملفات إلى مجلد المشروع
cd image_to_pdf
```

### 2. تثبيت الحزم
```bash
flutter pub get
```

### 3. تشغيل التطبيق
```bash
flutter run
```

### 4. بناء APK للإنتاج
```bash
flutter build apk --release
# الملف سيكون في: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📁 هيكل المشروع

```
lib/
├── main.dart                    # نقطة البداية
├── models/
│   └── pdf_settings.dart        # نموذج إعدادات PDF
├── screens/
│   ├── home_screen.dart         # الشاشة الرئيسية
│   └── result_screen.dart       # شاشة النتيجة
├── services/
│   └── pdf_service.dart         # خدمة التحويل
└── widgets/
    ├── image_grid.dart          # شبكة الصور
    └── settings_sheet.dart      # لوحة الإعدادات

android/
└── app/src/main/
    ├── AndroidManifest.xml      # الأذونات والإعدادات
    └── res/xml/file_paths.xml   # مسارات FileProvider
```

---

## 📦 الحزم المستخدمة

| الحزمة | الاستخدام |
|--------|-----------|
| `google_mlkit_document_scanner` | مسح الوثائق + كشف الحواف + تصحيح المنظور |
| `image_picker` | اختيار الصور |
| `pdf` | إنشاء ملفات PDF |
| `path_provider` | الوصول إلى مسارات التخزين |
| `permission_handler` | إدارة الأذونات |
| `share_plus` | مشاركة الملفات |
| `open_file` | فتح ملفات PDF |
| `flutter_image_compress` | ضغط الصور |

---

## 📱 الأذونات المطلوبة (Android)

- `READ_EXTERNAL_STORAGE` (Android ≤ 12)
- `READ_MEDIA_IMAGES` (Android 13+)
- `WRITE_EXTERNAL_STORAGE` (Android ≤ 9)
- `CAMERA` (للتصوير المباشر)

---

## 💾 مكان حفظ الملفات

يتم حفظ ملفات PDF في:
```
التخزين الداخلي/Android/data/com.example.image_to_pdf/files/PDFs/
```
