import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/gift_model.dart';
import '../models/order_model.dart';
import '../services/storage_service.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<GiftItem> _gifts = [];
  List<GiftOrder> _orders = [];
  bool _loading = true;
  final ImagePicker _picker = ImagePicker();

  final List<String> _statuses = ['قيد الانتظار', 'قيد التجهيز', 'جاهز للتوصيل', 'مكتمل', 'ملغي'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _refreshData();
  }

  Future<void> _refreshData() async {
    setState(() => _loading = true);
    final gifts = await StorageService.loadGifts();
    final orders = await StorageService.loadOrders();
    if (!mounted) return;
    setState(() {
      _gifts = gifts;
      _orders = orders;
      _loading = false;
    });
  }

  Future<void> _addGiftDialog() async {
    final titleCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'هدايا فاخرة');
    final descCtrl = TextEditingController();
    File? pickedFile;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFFAF6F0),
          title: const Text('إضافة صورة هدية جديدة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
                    if (img != null) {
                      setDialogState(() => pickedFile = File(img.path));
                    }
                  },
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFCBB89D)),
                    ),
                    child: pickedFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(pickedFile!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 42, color: Color(0xFF8C7355)),
                              SizedBox(height: 6),
                              Text('اضغط لاختيار صورة الهدية', style: TextStyle(color: Color(0xFF8C7355))),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'اسم الهدية *', filled: true, fillColor: Colors.white),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(labelText: 'التصنيف', filled: true, fillColor: Colors.white),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'وصف مختصر', filled: true, fillColor: Colors.white),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7A5C38), foregroundColor: Colors.white),
              onPressed: () async {
                if (pickedFile == null || titleCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('يرجى اختيار صورة وكتابة اسم الهدية.')),
                  );
                  return;
                }
                final savedPath = await StorageService.saveLocalImage(pickedFile!.path);
                final newGift = GiftItem(
                  id: 'g_${DateTime.now().millisecondsSinceEpoch}',
                  title: titleCtrl.text.trim(),
                  category: categoryCtrl.text.trim().isEmpty ? 'هدايا منوعة' : categoryCtrl.text.trim(),
                  imagePath: savedPath,
                  isAsset: false,
                  description: descCtrl.text.trim(),
                );
                _gifts.insert(0, newGift);
                await StorageService.saveGifts(_gifts);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                setState(() {});
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteGift(GiftItem gift) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الهدية'),
        content: Text('هل تريد حذف "${gift.title}" من المعرض؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      _gifts.removeWhere((e) => e.id == gift.id);
      await StorageService.saveGifts(_gifts);
      setState(() {});
    }
  }

  Future<void> _updateOrderStatus(GiftOrder order, String newStatus) async {
    setState(() => order.status = newStatus);
    await StorageService.saveOrders(_orders);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم المتجر'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF7A5C38),
          labelColor: const Color(0xFF3E3021),
          tabs: [
            Tab(icon: const Icon(Icons.photo_library_outlined), text: 'الهدايا (${_gifts.length})'),
            Tab(icon: const Icon(Icons.receipt_long_outlined), text: 'الطلبات (${_orders.length})'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGiftDialog,
        backgroundColor: const Color(0xFF7A5C38),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('إضافة هدية'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // Gifts Management Tab
                _gifts.isEmpty
                    ? const Center(child: Text('لا توجد هدايا مضافة حالياً.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                        itemCount: _gifts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (ctx, i) {
                          final g = _gifts[i];
                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            child: ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: g.isAsset
                                    ? Image.asset(g.imagePath, width: 54, height: 54, fit: BoxFit.cover)
                                    : Image.file(File(g.imagePath), width: 54, height: 54, fit: BoxFit.cover),
                              ),
                              title: Text(g.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(g.category),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => _deleteGift(g),
                              ),
                            ),
                          );
                        },
                      ),
                // Orders Management Tab
                _orders.isEmpty
                    ? const Center(child: Text('لا توجد طلبات مسجلة بعد.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
                        itemCount: _orders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final o = _orders[i];
                          return Card(
                            color: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('طلب: ${o.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF7A5C38))),
                                      Text(o.createdAt, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                                    ],
                                  ),
                                  const Divider(),
                                  if (o.giftTitle != null) Text('الهدية: ${o.giftTitle}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                  Text('العميل: ${o.customerName} (${o.customerPhone})'),
                                  Text('المستلم: ${o.recipientName}'),
                                  Text('العنوان: ${o.address}'),
                                  if (o.notes.isNotEmpty) Text('ملاحظات: ${o.notes}'),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      const Text('الحالة: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: DropdownButtonFormField<String>(
                                          value: _statuses.contains(o.status) ? o.status : _statuses.first,
                                          isDense: true,
                                          decoration: InputDecoration(
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                          ),
                                          items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                          onChanged: (val) {
                                            if (val != null) _updateOrderStatus(o, val);
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
    );
  }
}
