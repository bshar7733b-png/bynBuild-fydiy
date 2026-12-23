import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gift_model.dart';
import '../models/order_model.dart';

class StorageService {
  static const String _giftsKey = 'luxury_gifts_items_v1';
  static const String _ordersKey = 'luxury_gifts_orders_v1';
  static const String _orderCounterKey = 'luxury_gifts_counter_v1';

  static final List<GiftItem> defaultGifts = [
    GiftItem(id: 'g1', title: 'بوكس شوكولاتة سنيكرز وورد', category: 'شوكولاتة', imagePath: 'assets/gifts/gift_1.jpg', isAsset: true, description: 'تنسيق فاخر يجمع بين الشوكولاتة والورود.'),
    GiftItem(id: 'g2', title: 'باقة شوكولاتة وورد أسود', category: 'بوكيهات', imagePath: 'assets/gifts/gift_2.jpg', isAsset: true, description: 'تنسيق راقي بألوان فخمة وبطاقة إهداء.'),
    GiftItem(id: 'g3', title: 'بوكس برينجلز وشوكولاتة', category: 'بوكسات هدايا', imagePath: 'assets/gifts/gift_3.jpg', isAsset: true, description: 'هدية شبابية متكاملة مع ورود طبيعية.'),
    GiftItem(id: 'g4', title: 'ستاند شوكولاتة وورود حمراء', category: 'شوكولاتة', imagePath: 'assets/gifts/gift_4.jpg', isAsset: true, description: 'تشكيلة شوكولاتة فاخرة مزينة بالورد.'),
    GiftItem(id: 'g5', title: 'باقة شوكولاتة كريف وردية', category: 'بوكيهات', imagePath: 'assets/gifts/gift_5.jpg', isAsset: true, description: 'تغليف وردي ناعم مع ورود وشوكولاتة.'),
    GiftItem(id: 'g6', title: 'باقة كريف فخمة بالوردي', category: 'بوكيهات', imagePath: 'assets/gifts/gift_6.jpg', isAsset: true, description: 'تصميم مميز للمناسبات السعيدة.'),
    GiftItem(id: 'g7', title: 'باقة شوكولاتة سوداء وذهبي', category: 'بوكيهات', imagePath: 'assets/gifts/gift_7.jpg', isAsset: true, description: 'فخامة الأسود والذهبي مع ورد أبيض.'),
    GiftItem(id: 'g8', title: 'باقة قلب فيريرو روشيه وساعة', category: 'هدايا فاخرة', imagePath: 'assets/gifts/gift_8.jpg', isAsset: true, description: 'هدية ملكية مع ساعة نسائية وورد.'),
    GiftItem(id: 'g9', title: 'باقة دبدوب LOVE مع ورد أبيض', category: 'دباديب وورد', imagePath: 'assets/gifts/gift_9.jpg', isAsset: true, description: 'دبدوب لطيف مغلف بالأسود الفخم.'),
    GiftItem(id: 'g10', title: 'تنسيق كيندر وبوينو فاخر', category: 'شوكولاتة', imagePath: 'assets/gifts/gift_10.jpg', isAsset: true, description: 'لعشاق الكيندر مع ورود ناعمة.'),
    GiftItem(id: 'g11', title: 'باقة دبدوب أحمر وشوكولاتة', category: 'دباديب وورد', imagePath: 'assets/gifts/gift_11.jpg', isAsset: true, description: 'باقة غنية بالورود والشوكولاتة المتنوعة.'),
    GiftItem(id: 'g12', title: 'تنسيق شوكولاتة باونتي وورد أزرق', category: 'شوكولاتة', imagePath: 'assets/gifts/gift_12.jpg', isAsset: true, description: 'ألوان زرقاء هادئة ومميزة.'),
    GiftItem(id: 'g13', title: 'باقة ورد أحمر كلاسيكية', category: 'بوكيهات', imagePath: 'assets/gifts/gift_13.jpg', isAsset: true, description: 'تنسيق أنيق بالورد الأحمر والجبسوفيليا.'),
    GiftItem(id: 'g14', title: 'بوكس قلب ورد وشوكولاتة وهدايا نقدية', category: 'هدايا فاخرة', imagePath: 'assets/gifts/gift_14.jpg', isAsset: true, description: 'تنسيق مخصص للمناسبات والأعياد.'),
    GiftItem(id: 'g15', title: 'بوكس هدايا متكامل مع دمية وعطر', category: 'بوكسات هدايا', imagePath: 'assets/gifts/gift_15.jpg', isAsset: true, description: 'مجموعة هدايا متكاملة في بوكس أنيق.'),
    GiftItem(id: 'g16', title: 'هدية الماجد للعود مع ورد أحمر', category: 'عطور', imagePath: 'assets/gifts/gift_16.jpg', isAsset: true, description: 'تغليف أسود ملكي مع كيس فاخر.'),
    GiftItem(id: 'g17', title: 'بوكس ورد أحمر وعطر VIP', category: 'عطور', imagePath: 'assets/gifts/gift_17.jpg', isAsset: true, description: 'تنسيق دائري أنيق مع عطر فاخر.'),
    GiftItem(id: 'g18', title: 'عطر أميرة العرب مع ورد أحمر', category: 'عطور', imagePath: 'assets/gifts/gift_18.jpg', isAsset: true, description: 'فخامة العطر الشرقي مع تنسيق الورد.'),
    GiftItem(id: 'g19', title: 'عطر Nude Coral Diamond 150ml', category: 'عطور', imagePath: 'assets/gifts/gift_19.jpg', isAsset: true, description: 'عطر فاخر بتصميم أنيق وجذاب.'),
    GiftItem(id: 'g20', title: 'عطر Grey Pearl Diamond إبراهيم القرشي', category: 'عطور', imagePath: 'assets/gifts/gift_20.jpg', isAsset: true, description: '200 مل مع كيس إبراهيم القرشي الأصلي.'),
    GiftItem(id: 'g21', title: 'مجموعة عطور إبراهيم القرشي مع ورد', category: 'عطور', imagePath: 'assets/gifts/gift_21.jpg', isAsset: true, description: 'بوكس عطور فاخر مزين بالورود الطبيعية.'),
  ];

  static Future<List<GiftItem>> loadGifts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_giftsKey);
    if (raw == null || raw.isEmpty) {
      await saveGifts(defaultGifts);
      return List<GiftItem>.from(defaultGifts);
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => GiftItem.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return List<GiftItem>.from(defaultGifts);
    }
  }

  static Future<void> saveGifts(List<GiftItem> gifts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(gifts.map((e) => e.toJson()).toList());
    await prefs.setString(_giftsKey, encoded);
  }

  static Future<List<GiftOrder>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ordersKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => GiftOrder.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveOrders(List<GiftOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(orders.map((e) => e.toJson()).toList());
    await prefs.setString(_ordersKey, encoded);
  }

  static Future<String> generateOrderNumber() async {
    final prefs = await SharedPreferences.getInstance();
    final count = (prefs.getInt(_orderCounterKey) ?? 1000) + 1;
    await prefs.setInt(_orderCounterKey, count);
    final now = DateTime.now();
    return 'GF-${now.year % 100}${now.month.toString().padLeft(2, '0')}-$count';
  }

  static Future<String> copyAssetToCache(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final dir = await getTemporaryDirectory();
    final fileName = assetPath.split('/').last;
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
    return file.path;
  }

  static Future<String> saveLocalImage(String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final giftsDir = Directory('${dir.path}/custom_gifts');
    if (!await giftsDir.exists()) {
      await giftsDir.create(recursive: true);
    }
    final ext = sourcePath.contains('.') ? sourcePath.split('.').last : 'jpg';
    final fileName = 'gift_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final dest = File('${giftsDir.path}/$fileName');
    await File(sourcePath).copy(dest.path);
    return dest.path;
  }
}
