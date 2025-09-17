import 'package:flutter/material.dart';
import 'splash_page.dart';
import 'home_page.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  // التأكد من تهيئة Flutter Binding قبل استخدام Hive
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة Hive
  await Hive.initFlutter();
  // فتح الصندوق الذي سنحتاجه لتخزين الطلعات
  await Hive.openBox<Map<dynamic, dynamic>>('shoppingTripsBox');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // تم إضافة هذا الويدجت لتطبيق الاتجاه من اليمين لليسار على التطبيق بالكامل
    return Directionality(
      textDirection: TextDirection.rtl,
      child: MaterialApp(
        title: 'مُشترياتي',
        theme: ThemeData(
          primarySwatch: Colors.teal,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          // تحديد الخط الافتراضي للتطبيق لضمان دعم اللغة العربية بشكل جيد
          fontFamily: GoogleFonts.ibmPlexSansArabic().fontFamily,
        ),
        debugShowCheckedModeBanner: false,
        home: const SplashPage(),
        routes: {
          '/home': (context) => const HomePage(),
        },
      ),
    );
  }
}
