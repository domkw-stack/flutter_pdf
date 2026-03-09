import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF13131E),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const ImageToPdfApp());
}

class ImageToPdfApp extends StatelessWidget {
  const ImageToPdfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'محول الصور إلى PDF',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6C63FF),
          secondary: Color(0xFF4FC3F7),
          surface: Color(0xFF13131E),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0F14),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
