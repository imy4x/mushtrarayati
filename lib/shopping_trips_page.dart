import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'trip_details_page.dart';

// دالة مساعدة لتحويل القيمة إلى عدد عشري بشكل آمن
double _safeToDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

// دالة لتنسيق الأرقام مع فواصل الآلاف بدون حزمة خارجية
String formatNumber(double number) {
  String value = number.toStringAsFixed(0);
  return value.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
}


class ShoppingTripsPage extends StatefulWidget {
  const ShoppingTripsPage({super.key});

  @override
  State<ShoppingTripsPage> createState() => _ShoppingTripsPageState();
}

class _ShoppingTripsPageState extends State<ShoppingTripsPage> with SingleTickerProviderStateMixin {
  late AnimationController _bannerController;
  late Animation<double> _bannerWidthAnimation;

  final TextEditingController _tripNameController = TextEditingController();
  final TextEditingController _tripBudgetController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final GlobalKey<AnimatedListState> _animatedListKey = GlobalKey<AnimatedListState>();

  late Box<Map> _tripsBox;
  late Future<void> _hiveInitFuture;
  List<Map> _localTrips = [];

  @override
  void initState() {
    super.initState();
    _hiveInitFuture = _initHive();
    _bannerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bannerWidthAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _bannerController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initHive() async {
    _tripsBox = Hive.box<Map>('shoppingTripsBox');
    _localTrips = _tripsBox.values.toList().cast<Map>();
  }

  void _addTrip(Map<dynamic, dynamic> newTrip) {
    _tripsBox.add(newTrip);
    setState(() {
      _localTrips.add(newTrip);
      _animatedListKey.currentState?.insertItem(_localTrips.length - 1);
    });
  }

  void _showCustomNotification(String title, String message, {Color? titleColor}) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          backgroundColor: const Color(0xFFF7F9FC),
          title: Text(title, style: GoogleFonts.marhey(fontSize: 20, fontWeight: FontWeight.bold, color: titleColor ?? const Color(0xFF00695C))),
          content: Text(message, style: GoogleFonts.ibmPlexSansArabic(fontSize: 16, color: Colors.grey[800])),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF00695C)),
              child: const Text('حسناً'),
            ),
          ],
        );
      },
    );
  }

  void _deleteTrip(dynamic key, Map tripToDelete, int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text('حذف الطلعة', style: GoogleFonts.marhey(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red[700])),
          content: Text('هل أنت متأكد أنك تريد حذف "${tripToDelete['name'] ?? 'هذه الطلعة'}"؟', style: GoogleFonts.ibmPlexSansArabic(fontSize: 16)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء', style: GoogleFonts.ibmPlexSansArabic(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                _animatedListKey.currentState?.removeItem(index, (context, animation) => _buildRemovedItem(tripToDelete, animation), duration: const Duration(milliseconds: 300));
                setState(() {
                  _localTrips.removeAt(index);
                });
                _tripsBox.delete(key);
                Navigator.of(context).pop();
                _showCustomNotification('تم الحذف', 'تم حذف "${tripToDelete['name'] ?? ''}" بنجاح!', titleColor: Colors.red[700]);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRemovedItem(Map item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          margin: const EdgeInsets.symmetric(vertical: 8),
          child: ListTile(
            title: Text(item['name'] ?? 'لا يوجد اسم', style: GoogleFonts.marhey(color: const Color(0xFF00695C))),
          ),
        ),
      ),
    );
  }

  void _showAddTripDialog() {
    _tripNameController.clear();
    _tripBudgetController.clear();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('إنشاء طلعة تسوق جديدة', style: GoogleFonts.marhey(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF00695C)), textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _tripNameController,
                    decoration: InputDecoration(labelText: 'اسم الطلعة (اختياري)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                    textDirection: TextDirection.rtl,
                  ),
                  const SizedBox(height: 15),
                  TextFormField(
                    controller: _tripBudgetController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: 'الميزانية (اختياري)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                    textDirection: TextDirection.rtl,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('إلغاء', style: GoogleFonts.ibmPlexSansArabic(color: Colors.grey[600])),
            ),
            ElevatedButton(
              onPressed: () {
                String tripName = _tripNameController.text;
                if (tripName.isEmpty) {
                  final now = DateTime.now();
                  const Map<int, String> arabicDays = {
                    1: 'الاثنين', 2: 'الثلاثاء', 3: 'الأربعاء', 4: 'الخميس',
                    5: 'الجمعة', 6: 'السبت', 7: 'الأحد',
                  };
                  final dayName = arabicDays[now.weekday] ?? '';
                  tripName = "طلعة يوم $dayName ${now.day}/${now.month}/${now.year}";
                }

                final newTrip = {
                  'name': tripName,
                  'budget': double.tryParse(_tripBudgetController.text) ?? 0.0,
                  'currency': 'ر.ي', // عملة افتراضية
                  'categories': [],
                };
                _addTrip(newTrip);
                Navigator.of(context).pop();
                _showCustomNotification('تم الإنشاء', 'تم إنشاء "$tripName" بنجاح!');
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00695C), foregroundColor: Colors.white),
              child: const Text('إنشاء'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _bannerController.dispose();
    _tripNameController.dispose();
    _tripBudgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE0F7FA), Color(0xFFF1F8E9), Color(0xFFFFFDE7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            FutureBuilder(
              future: _hiveInitFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  return ValueListenableBuilder<Box<Map>>(
                    valueListenable: Hive.box<Map>('shoppingTripsBox').listenable(),
                    builder: (context, box, _) {
                      if (box.values.isEmpty) {
                        return Center(
                          child: Text('لا توجد طلعات تسوق بعد.\nانقر على زر "+" للبدء!', style: GoogleFonts.ibmPlexSansArabic(fontSize: 18, color: Colors.grey[600]), textAlign: TextAlign.center),
                        );
                      }
                      _localTrips = box.values.toList().cast<Map>();
                      return AnimatedList(
                        key: _animatedListKey,
                        padding: EdgeInsets.only(top: screenSize.height * 0.2, bottom: screenSize.height * 0.12, left: screenSize.width * 0.04, right: screenSize.width * 0.04),
                        initialItemCount: _localTrips.length,
                        itemBuilder: (context, index, animation) {
                          final trip = _localTrips[index];
                          final hiveKey = box.keyAt(index);
                          final budget = _safeToDouble(trip['budget']);
                          final formattedBudget = formatNumber(budget);
                          return SizeTransition(
                            sizeFactor: animation,
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TripDetailsPage(
                                      tripData: trip,
                                      hiveKey: hiveKey,
                                    ),
                                  ),
                                );
                              },
                              child: Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                elevation: 5,
                                color: const Color(0xFFE0EBF0),
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _deleteTrip(hiveKey, trip, index),
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(trip['name'] ?? 'لا يوجد اسم', style: GoogleFonts.marhey(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF00695C))),
                                            const SizedBox(height: 4),
                                            Text('الميزانية: $formattedBudget ${trip['currency'] ?? ''}', style: GoogleFonts.ibmPlexSansArabic(fontSize: 16, color: Colors.grey[700])),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: double.infinity,
                height: screenSize.height * 0.2,
                decoration: BoxDecoration(
                  color: const Color(0xFF00695C),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.elliptical(300, 80)),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 5))],
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40.0),
                    child: Text('طلعاتي', style: GoogleFonts.marhey(fontSize: screenSize.width * 0.09, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: screenSize.height * 0.04,
              left: screenSize.width * 0.04,
              child: FloatingActionButton(
                onPressed: _showAddTripDialog,
                backgroundColor: const Color(0xFF00695C),
                foregroundColor: Colors.white,
                child: const Icon(Icons.add, size: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
