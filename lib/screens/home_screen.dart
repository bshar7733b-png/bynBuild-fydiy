import 'dart:io';
import 'package:flutter/material.dart';
import '../models/gift_model.dart';
import '../services/storage_service.dart';
import 'admin_screen.dart';
import 'order_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _adminPin = '773331';

  List<GiftItem> _allGifts = [];
  String _selectedCategory = 'الكل';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGifts();
  }

  Future<void> _loadGifts() async {
    setState(() => _loading = true);
    final gifts = await StorageService.loadGifts();
    if (!mounted) return;
    setState(() {
      _allGifts = gifts;
      _loading = false;
    });
  }

  List<String> get _categories {
    final cats = <String>{'الكل'};
    for (final g in _allGifts) {
      cats.add(g.category);
    }
    return cats.toList();
  }

  List<GiftItem> get _filteredGifts {
    if (_selectedCategory == 'الكل') return _allGifts;
    return _allGifts.where((g) => g.category == _selectedCategory).toList();
  }

  Future<void> _openAdminLogin() async {
    final pinCtrl = TextEditingController();
    final granted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFAF6F0),
        title: const Text('دخول لوحة التحكم'),
        content: TextField(
          controller: pinCtrl,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'أدخل رمز المالك',
            prefixIcon: Icon(Icons.lock_outline),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A5C38), foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, pinCtrl.text.trim() == _adminPin),
            child: const Text('دخول'),
          ),
        ],
      ),
    );

    if (granted == true && mounted) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen()));
      _loadGifts();
    } else if (granted == false && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرمز غير صحيح'), backgroundColor: Colors.red),
      );
    }
  }

  void _showGiftDetails(GiftItem gift) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFAF6F0),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 290,
                child: gift.isAsset
                    ? Image.asset(gift.imagePath, fit: BoxFit.cover)
                    : Image.file(File(gift.imagePath), fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 14),
            Text(gift.title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF3E3021))),
            const SizedBox(height: 4),
            Text(gift.category, style: const TextStyle(fontSize: 13, color: Color(0xFF8C7355), fontWeight: FontWeight.w600)),
            if (gift.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(gift.description, style: const TextStyle(fontSize: 14, color: Colors.black87)),
            ],
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => OrderScreen(selectedGift: gift)));
                },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('اطلب هذه الهدية الآن عبر واتساب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7A5C38),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gifts = _filteredGifts;
    return Scaffold(
      appBar: AppBar(
        title: const Text('متجر الهدايا الفخمة'),
        actions: [
          IconButton(
            tooltip: 'لوحة التحكم',
            icon: const Icon(Icons.admin_panel_settings_outlined),
            onPressed: _openAdminLogin,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderScreen())),
        backgroundColor: const Color(0xFF7A5C38),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_photo_alternate_outlined),
        label: const Text('اطلب بصورة من عندك'),
      ),
      body: Column(
        children: [
          // Categories bar
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, i) {
                final cat = _categories[i];
                final isSelected = cat == _selectedCategory;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                  selectedColor: const Color(0xFF7A5C38),
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF3E3021),
                    fontWeight: FontWeight.w600,
                  ),
                  side: const BorderSide(color: Color(0xFFE6DCCA)),
                );
              },
            ),
          ),
          // Gifts Grid
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : gifts.isEmpty
                    ? const Center(child: Text('لا توجد هدايا في هذا التصنيف حالياً.'))
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 6, 12, 86),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemCount: gifts.length,
                        itemBuilder: (ctx, i) {
                          final g = gifts[i];
                          return GestureDetector(
                            onTap: () => _showGiftDetails(g),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE6DCCA)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.brown.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(17)),
                                      child: g.isAsset
                                          ? Image.asset(g.imagePath, fit: BoxFit.cover)
                                          : Image.file(File(g.imagePath), fit: BoxFit.cover),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          g.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: Color(0xFF3E3021)),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(g.category, style: const TextStyle(fontSize: 11.5, color: Color(0xFF8C7355))),
                                            const Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: Color(0xFF7A5C38)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
