import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'shopping_trips_page.dart'; // تم تغيير اسم الملف المستورد

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isPortrait = screenSize.height > screenSize.width;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE0F7FA),
              Color(0xFFF1F8E9),
              Color(0xFFFFFDE7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isPortrait ? screenSize.width * 0.08 : screenSize.height * 0.08,
              vertical: isPortrait ? screenSize.height * 0.05 : screenSize.width * 0.05,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(isPortrait ? screenSize.width * 0.06 : screenSize.height * 0.06),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        spreadRadius: 2,
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Text(
                    'تطبيق "مُشترياتي" هو مساعدك الشخصي لتنظيم طلعات التسوق بكل سهولة وذكاء. سواء كنت تخطط لجولة في المركز التجاري، أو شراء احتياجات المنزل الأسبوعية، نحن هنا لنجعل تجربتك منظمة وممتعة.\n\nخطط لميزانيتك، أنشئ قوائم مشترياتك، تابع ما تم شراؤه وما تبقى، وتأكد من أنك لا تتجاوز ميزانيتك المحددة. كل ذلك في مكان واحد.',
                    style: GoogleFonts.ibmPlexSansArabic(
                      fontSize: isPortrait ? screenSize.width * 0.045 : screenSize.height * 0.045,
                      color: Colors.grey[850],
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                ),
                SizedBox(height: isPortrait ? screenSize.height * 0.05 : screenSize.width * 0.05),
                SizedBox(
                  width: isPortrait ? screenSize.width * 0.8 : screenSize.height * 0.6,
                  height: isPortrait ? screenSize.height * 0.08 : screenSize.width * 0.08,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ShoppingTripsPage()), // الانتقال للصفحة الجديدة
                      );
                    },
                    icon: Icon(Icons.shopping_cart_outlined, size: isPortrait ? screenSize.width * 0.07 : screenSize.height * 0.07), // تم تغيير الأيقونة
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'ابدأ التسوق', // تم تغيير النص
                        style: GoogleFonts.marhey(
                          fontSize: isPortrait ? screenSize.width * 0.06 : screenSize.height * 0.06,
                          fontWeight: FontWeight.bold,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00695C),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(color: Colors.white.withOpacity(0.4), width: 1),
                      ),
                      elevation: 10,
                      shadowColor: Colors.black.withOpacity(0.25),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
