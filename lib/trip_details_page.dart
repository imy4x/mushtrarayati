import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Helper Functions
double _safeToDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

int _safeToInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 1; // Default quantity to 1
  return value ?? 1;
}

// --- دالة تنسيق الأرقام بدون حزمة خارجية ---
String formatCurrency(double amount) {
  // تحويل الرقم إلى نص بدون كسور عشرية
  String value = amount.toStringAsFixed(0);
  // استخدام تعبير نمطي لإضافة الفاصلة كل ثلاثة أرقام
  return value.replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]},',
  );
}

Future<void> _showCustomNotification(
  BuildContext context,
  String title,
  String message, {
  Color? titleColor,
}) async {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text(
            title,
            style: GoogleFonts.marhey(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: titleColor ?? const Color(0xFF00695C),
            ),
          ),
          content: Text(
            message,
            style: GoogleFonts.ibmPlexSansArabic(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('حسناً'),
            ),
          ],
        ),
      );
    },
  );
}

// Main Page Widget
class TripDetailsPage extends StatefulWidget {
  final Map tripData;
  final dynamic hiveKey;

  const TripDetailsPage({
    super.key,
    required this.tripData,
    required this.hiveKey,
  });

  @override
  State<TripDetailsPage> createState() => _TripDetailsPageState();
}

class _TripDetailsPageState extends State<TripDetailsPage> {
  late Box<Map> _tripsBox;
  late Map _currentTripData;

  @override
  void initState() {
    super.initState();
    _tripsBox = Hive.box<Map>('shoppingTripsBox');
    _currentTripData = _deepSanitizeTripData(Map.from(widget.tripData));
  }

  Map<dynamic, dynamic> _deepSanitizeTripData(Map<dynamic, dynamic> tripData) {
    final sanitizedData = Map.from(tripData);
    sanitizedData['budget'] = _safeToDouble(sanitizedData['budget']);

    if (sanitizedData['categories'] is List) {
      final sanitizedCategories = (sanitizedData['categories'] as List)
          .map<Map>((category) {
            if (category is! Map) return {};
            final sanitizedCategory = Map.from(category);
            if (sanitizedCategory['items'] is List) {
              final sanitizedItems = (sanitizedCategory['items'] as List)
                  .map<Map>((item) {
                    if (item is! Map) return {};
                    final sanitizedItem = Map.from(item);
                    sanitizedItem['quantity'] = _safeToInt(
                      sanitizedItem['quantity'],
                    );
                    sanitizedItem['unit'] = sanitizedItem['unit'] ?? 'حبة';
                    sanitizedItem['targetPrice'] = _safeToDouble(
                      sanitizedItem['targetPrice'],
                    );
                    sanitizedItem['actualPrice'] = _safeToDouble(
                      sanitizedItem['actualPrice'],
                    );
                    sanitizedItem['isPurchased'] =
                        sanitizedItem['isPurchased'] ?? false;
                    return sanitizedItem;
                  })
                  .toList();
              sanitizedCategory['items'] = sanitizedItems;
            } else {
              sanitizedCategory['items'] = [];
            }
            return sanitizedCategory;
          })
          .toList();
      sanitizedData['categories'] = sanitizedCategories;
    } else {
      sanitizedData['categories'] = [];
    }
    return sanitizedData;
  }

  void _updateTripData() {
    _tripsBox.put(widget.hiveKey, _currentTripData);
  }

  double _calculateTotalExpenses() {
    if (_currentTripData['categories'] is! List) return 0.0;
    double total = 0.0;
    for (var category in (_currentTripData['categories'] as List)) {
      if (category is Map && category['items'] is List) {
        for (var item in (category['items'] as List)) {
          if (item is Map && item['isPurchased'] == true) {
            total +=
                _safeToDouble(item['actualPrice']) *
                _safeToInt(item['quantity']);
          }
        }
      }
    }
    return total;
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('إضافة قائمة جديدة', style: GoogleFonts.marhey()),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(labelText: 'اسم القائمة'),
            textAlign: TextAlign.right,
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                if (controller.text.isNotEmpty) {
                  final newCategory = {
                    'categoryName': controller.text,
                    'items': [],
                  };
                  (_currentTripData['categories'] as List).add(newCategory);
                  _updateTripData();
                  Navigator.pop(context);
                  _showCustomNotification(
                    context,
                    'تمت الإضافة',
                    'تمت إضافة قائمة "${controller.text}" بنجاح.',
                  );
                }
              },
              child: const Text('إضافة'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAddItem(String categoryName, Map<dynamic, dynamic> newItem) {
    final category = (_currentTripData['categories'] as List).firstWhere(
      (cat) => cat['categoryName'] == categoryName,
    );
    (category['items'] as List).add(newItem);
    _updateTripData();
  }

  void _handleEditItem(
    String categoryName,
    int itemIndex,
    Map<dynamic, dynamic> updatedItem,
  ) {
    final category = (_currentTripData['categories'] as List).firstWhere(
      (cat) => cat['categoryName'] == categoryName,
    );
    (category['items'] as List)[itemIndex] = updatedItem;
    _updateTripData();
  }

  void _handleDeleteItem(String categoryName, int itemIndex) {
    final category = (_currentTripData['categories'] as List).firstWhere(
      (cat) => cat['categoryName'] == categoryName,
    );
    (category['items'] as List).removeAt(itemIndex);
    _updateTripData();
    _showCustomNotification(
      context,
      'تم الحذف',
      'تم حذف العنصر بنجاح.',
      titleColor: Colors.red,
    );
  }

  void _handleDeleteCategory(String categoryName) {
    (_currentTripData['categories'] as List).removeWhere(
      (cat) => cat['categoryName'] == categoryName,
    );
    _updateTripData();
    _showCustomNotification(
      context,
      'تم الحذف',
      'تم حذف القائمة بنجاح.',
      titleColor: Colors.red,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: ValueListenableBuilder(
        valueListenable: _tripsBox.listenable(keys: [widget.hiveKey]),
        builder: (context, Box<Map> box, _) {
          final freshData = box.get(widget.hiveKey) ?? widget.tripData;
          _currentTripData = _deepSanitizeTripData(Map.from(freshData));

          final totalExpenses = _calculateTotalExpenses();
          final budget = _safeToDouble(_currentTripData['budget']);
          final remainingBudget = budget - totalExpenses;
          final currencySymbol = _currentTripData['currency'] ?? 'ر.ي';

          return Stack(
            children: [
              Container(
                height: screenSize.height * 0.25,
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: screenSize.height * 0.06,
                  left: 16,
                  right: 16,
                  bottom: 16,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF00695C),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: Text(
                            _currentTripData['name'] ?? 'تفاصيل الطلعة',
                            style: GoogleFonts.marhey(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildBudgetInfo(
                          'المتبقي',
                          remainingBudget,
                          currencySymbol,
                          remainingBudget < 0
                              ? Colors.redAccent[100]!
                              : Colors.white,
                        ),
                        _buildBudgetInfo(
                          'الصرفيات',
                          totalExpenses,
                          currencySymbol,
                          Colors.white,
                        ),
                        _buildBudgetInfo(
                          'الميزانية',
                          budget,
                          currencySymbol,
                          Colors.white,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(top: screenSize.height * 0.25),
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 10, bottom: 80),
                  itemCount: (_currentTripData['categories'] as List).length,
                  itemBuilder: (context, index) {
                    final category =
                        (_currentTripData['categories'] as List)[index];
                    return CategorySection(
                      categoryName: category['categoryName'] ?? 'قائمة',
                      categoryItems: List<Map>.from(category['items'] ?? []),
                      currencySymbol: currencySymbol,
                      onAddItem: (newItem) =>
                          _handleAddItem(category['categoryName'], newItem),
                      onEditItem: (itemIndex, updatedItem) => _handleEditItem(
                        category['categoryName'],
                        itemIndex,
                        updatedItem,
                      ),
                      onDeleteItem: (itemIndex) => _handleDeleteItem(
                        category['categoryName'],
                        itemIndex,
                      ),
                      onDeleteCategory: () =>
                          _handleDeleteCategory(category['categoryName']),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddCategoryDialog,
        label: Text('إضافة قائمة', style: GoogleFonts.marhey()),
        icon: const Icon(Icons.add),
        backgroundColor: const Color(0xFF00695C),
        foregroundColor: Colors.white,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Widget _buildBudgetInfo(
    String label,
    double value,
    String symbol,
    Color valueColor,
  ) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.ibmPlexSansArabic(
            fontSize: 14,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 4),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                symbol,
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                formatCurrency(value),
                style: GoogleFonts.ibmPlexSansArabic(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CategorySection extends StatefulWidget {
  final String categoryName;
  final List<Map> categoryItems;
  final String currencySymbol;
  final Function(Map<dynamic, dynamic> newItem) onAddItem;
  final Function(int itemIndex, Map<dynamic, dynamic> updatedItem) onEditItem;
  final Function(int itemIndex) onDeleteItem;
  final VoidCallback onDeleteCategory;

  const CategorySection({
    super.key,
    required this.categoryName,
    required this.categoryItems,
    required this.currencySymbol,
    required this.onAddItem,
    required this.onEditItem,
    required this.onDeleteItem,
    required this.onDeleteCategory,
  });

  @override
  State<CategorySection> createState() => _CategorySectionState();
}

class _CategorySectionState extends State<CategorySection> {
  bool _isExpanded = true;

  void _showItemDialog({int? itemIndex, Map? itemData}) {
    final isEditing = itemIndex != null && itemData != null;
    final nameController = TextEditingController(
      text: itemData?['itemName'] ?? '',
    );
    final quantityController = TextEditingController(
      text: (itemData?['quantity'] ?? '1').toString(),
    );
    final priceController = TextEditingController(
      text: (itemData?['targetPrice'] ?? '').toString(),
    );
    String selectedUnit = itemData?['unit'] ?? 'حبة';
    final List<String> units = ['حبة', 'كيلو', 'طبق', 'لتر', 'علبة', 'كرتون'];

    showDialog(
      context: context,
      builder: (context) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              isEditing ? 'تعديل عنصر' : 'إضافة عنصر جديد',
              style: GoogleFonts.marhey(),
            ),
            content: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameController,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          labelText: 'اسم العنصر',
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: quantityController,
                              textAlign: TextAlign.right,
                              decoration: const InputDecoration(
                                labelText: 'الكمية',
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField<String>(
                              value: selectedUnit,
                              items: units
                                  .map(
                                    (String unit) => DropdownMenuItem<String>(
                                      value: unit,
                                      child: Text(unit),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (newValue) =>
                                  setState(() => selectedUnit = newValue!),
                              decoration: const InputDecoration(
                                labelText: 'الوحدة',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: priceController,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          labelText: 'السعر المستهدف (للوحدة)',
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  final item = {
                    'itemName': nameController.text,
                    'quantity': _safeToInt(quantityController.text),
                    'unit': selectedUnit,
                    'targetPrice': _safeToDouble(priceController.text),
                    'isPurchased': itemData?['isPurchased'] ?? false,
                    'actualPrice': itemData?['actualPrice'] ?? 0.0,
                  };
                  isEditing
                      ? widget.onEditItem(itemIndex!, item)
                      : widget.onAddItem(item);
                  Navigator.pop(context);
                },
                child: Text(isEditing ? 'حفظ' : 'إضافة'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handlePurchase(int itemIndex, Map item, bool isPurchased) {
    if (isPurchased) {
      final priceController = TextEditingController(
        text: (item['targetPrice'] ?? 0.0).toString(),
      );
      showDialog(
        context: context,
        builder: (context) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text('تأكيد الشراء', style: GoogleFonts.marhey()),
            content: TextField(
              controller: priceController,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                labelText: 'السعر الفعلي (للوحدة)',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  final updatedItem = Map.from(item)
                    ..['isPurchased'] = true
                    ..['actualPrice'] = _safeToDouble(priceController.text);
                  widget.onEditItem(itemIndex, updatedItem);
                  Navigator.pop(context);
                },
                child: const Text('تأكيد'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
            ],
          ),
        ),
      );
    } else {
      final updatedItem = Map.from(item)
        ..['isPurchased'] = false
        ..['actualPrice'] = 0.0;
      widget.onEditItem(itemIndex, updatedItem);
    }
  }

  double _calculateTotalTargetPrice(List<Map> items) => items.fold(
    0.0,
    (sum, item) =>
        sum +
        (_safeToDouble(item['targetPrice']) * _safeToInt(item['quantity'])),
  );
  double _calculateTotalActualPrice(List<Map> items) => items.fold(
    0.0,
    (sum, item) =>
        sum +
        (_safeToDouble(item['actualPrice']) * _safeToInt(item['quantity'])),
  );

  @override
  Widget build(BuildContext context) {
    final unpurchasedItems = widget.categoryItems
        .where((item) => item['isPurchased'] != true)
        .toList();
    final purchasedItems = widget.categoryItems
        .where((item) => item['isPurchased'] == true)
        .toList();
    final totalTargetPrice = _calculateTotalTargetPrice(unpurchasedItems);
    final totalActualPrice = _calculateTotalActualPrice(purchasedItems);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 4,
      color: const Color.fromARGB(255, 233, 243, 248),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.redAccent,
                    ),
                    onPressed: widget.onDeleteCategory,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline,
                      color: Color(0xFF00695C),
                    ),
                    onPressed: () => _showItemDialog(),
                  ),
                  Expanded(
                    child: Text(
                      widget.categoryName,
                      style: GoogleFonts.marhey(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF00695C),
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Column(
                children: [
                  if (unpurchasedItems.isNotEmpty) ...[
                    _buildSectionHeader(
                      'قائمة التسوق',
                      Icons.shopping_cart_checkout_rounded,
                      Colors.grey.shade700,
                    ),
                    ...unpurchasedItems.asMap().entries.map(
                      (entry) => _buildItemTile(
                        entry.value,
                        widget.categoryItems.indexOf(entry.value),
                      ),
                    ),
                    _buildTotalRow('الإجمالي المستهدف:', totalTargetPrice),
                  ],
                  if (purchasedItems.isNotEmpty) ...[
                    const Divider(height: 20),
                    _buildSectionHeader(
                      'المشتريات',
                      Icons.check_circle_rounded,
                      Colors.green.shade800,
                    ),
                    ...purchasedItems.asMap().entries.map(
                      (entry) => _buildItemTile(
                        entry.value,
                        widget.categoryItems.indexOf(entry.value),
                      ),
                    ),
                    _buildTotalRow('الإجمالي الفعلي:', totalActualPrice),
                  ],
                  if (widget.categoryItems.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'القائمة فارغة، أضف عنصراً جديداً!',
                        style: GoogleFonts.ibmPlexSansArabic(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            crossFadeState: _isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            title,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, color: color, size: 22),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String title, double total) {
    return Padding(
      padding: const EdgeInsets.only(top: 12.0, right: 8.0, left: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.currencySymbol,
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF00695C),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  formatCurrency(total),
                  style: GoogleFonts.ibmPlexSansArabic(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF00695C),
                  ),
                ),
              ],
            ),
          ),
          Text(
            title,
            style: GoogleFonts.ibmPlexSansArabic(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTile(Map item, int index) {
    bool isPurchased = item['isPurchased'] ?? false;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: PopupMenuButton<String>(
        onSelected: (result) {
          if (result == 'edit') {
            _showItemDialog(itemIndex: index, itemData: item);
          } else if (result == 'delete') {
            widget.onDeleteItem(index);
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, color: Colors.blue),
                SizedBox(width: 8),
                Text('تعديل'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red),
                SizedBox(width: 8),
                Text('حذف'),
              ],
            ),
          ),
        ],
      ),
      title: Text(
        item['itemName'] ?? 'عنصر',
        textAlign: TextAlign.right,
        style: GoogleFonts.ibmPlexSansArabic(
          fontSize: 16,
          decoration:
              isPurchased ? TextDecoration.lineThrough : TextDecoration.none,
          color: isPurchased ? Colors.grey.shade600 : Colors.black87,
          fontWeight: isPurchased ? FontWeight.normal : FontWeight.w500,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'الكمية: ${item['quantity']} ${item['unit']}',
            style: GoogleFonts.ibmPlexSansArabic(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.currencySymbol,
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      ' ${formatCurrency(_safeToDouble(item['targetPrice']))}',
                      style: GoogleFonts.ibmPlexSansArabic(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                'السعر المستهدف:',
                style: GoogleFonts.ibmPlexSansArabic(
                  color: Colors.grey.shade600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          if (isPurchased)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.currencySymbol,
                        style: GoogleFonts.ibmPlexSansArabic(
                          color: Colors.green.shade700,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        ' ${formatCurrency(_safeToDouble(item['actualPrice']))}',
                        style: GoogleFonts.ibmPlexSansArabic(
                          color: Colors.green.shade700,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'السعر الفعلي:',
                  style: GoogleFonts.ibmPlexSansArabic(
                    color: Colors.green.shade700,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
        ],
      ),
      trailing: Checkbox(
        value: isPurchased,
        onChanged: (bool? value) {
          if (value != null) _handlePurchase(index, item, value);
        },
        activeColor: const Color(0xFF00695C),
      ),
    );
  }
}
