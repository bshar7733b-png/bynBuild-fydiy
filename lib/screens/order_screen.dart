import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/gift_model.dart';
import '../models/order_model.dart';
import '../services/storage_service.dart';
import '../services/whatsapp_service.dart';

class OrderScreen extends StatefulWidget {
  final GiftItem? selectedGift;
  const OrderScreen({super.key, this.selectedGift});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _recipientNameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  File? _customImage;
  bool _isSending = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _recipientNameCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickCustomImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, imageQuality: 85);
      if (picked != null) {
        setState(() {
          _customImage = File(picked.path);
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر اختيار الصورة، يرجى التحقق من الصلاحيات.')),
      );
    }
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSending = true);
    try {
      final orderNum = await StorageService.generateOrderNumber();
      String? savedCustomImg;
      if (_customImage != null) {
        savedCustomImg = await StorageService.saveLocalImage(_customImage!.path);
      }

      final order = GiftOrder(
        orderNumber: orderNum,
        customerName: _customerNameCtrl.text.trim(),
        customerPhone: _customerPhoneCtrl.text.trim(),
        recipientName: _recipientNameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        giftTitle: widget.selectedGift?.title,
        giftImagePath: widget.selectedGift?.imagePath,
        giftImageIsAsset: widget.selectedGift?.isAsset,
        customImagePath: savedCustomImg,
        createdAt: DateTime.now().toIso8601String().substring(0, 16).replaceAll('T', ' '),
        status: 'قيد الانتظار',
      );

      final existing = await StorageService.loadOrders();
      existing.insert(0, order);
      await StorageService.saveOrders(existing);

      final List<String> imagesToAttach = [];
      if (widget.selectedGift != null) {
        if (widget.selectedGift!.isAsset) {
          final cached = await StorageService.copyAssetToCache(widget.selectedGift!.imagePath);
          imagesToAttach.add(cached);
        } else if (File(widget.selectedGift!.imagePath).existsSync()) {
          imagesToAttach.add(widget.selectedGift!.imagePath);
        }
      }
      if (savedCustomImg != null && File(savedCustomImg).existsSync()) {
        imagesToAttach.add(savedCustomImg);
      }

      final buffer = StringBuffer();
      buffer.writeln('🎁 *طلب هدية جديد*');
      buffer.writeln('━━━━━━━━━━━━━━━━');
      buffer.writeln('رقم الطلب: *$orderNum*');
      if (widget.selectedGift != null) {
        buffer.writeln('الهدية المختارة: ${widget.selectedGift!.title}');
      } else {
        buffer.writeln('نوع الطلب: طلب خاص / صورة من العميل');
      }
      buffer.writeln('اسم العميل: ${order.customerName}');
      buffer.writeln('رقم العميل: ${order.customerPhone}');
      buffer.writeln('اسم المستلم: ${order.recipientName}');
      buffer.writeln('العنوان: ${order.address}');
      if (order.notes.isNotEmpty) {
        buffer.writeln('ملاحظات: ${order.notes}');
      }
      if (imagesToAttach.isNotEmpty) {
        buffer.writeln('━━━━━━━━━━━━━━━━');
        buffer.writeln('تم إرفاق ${imagesToAttach.length} صورة مع الطلب.');
      }

      final ok = await WhatsAppService.sendOrder(
        message: buffer.toString(),
        imagePaths: imagesToAttach,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'تم حفظ الطلب ($orderNum) وتحويلك إلى واتساب.'
                : 'تم حفظ الطلب ($orderNum). يرجى تثبيت واتساب للإرسال المباشر.',
          ),
          backgroundColor: const Color(0xFF7A5C38),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء تنفيذ الطلب: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gift = widget.selectedGift;
    return Scaffold(
      appBar: AppBar(
        title: Text(gift != null ? 'طلب الهدية' : 'طلب خاص بصورة'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (gift != null) ...[
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE6DCCA)),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: gift.isAsset
                          ? Image.asset(gift.imagePath, width: 82, height: 82, fit: BoxFit.cover)
                          : Image.file(File(gift.imagePath), width: 82, height: 82, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(gift.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF3E3021))),
                          const SizedBox(height: 4),
                          Text(gift.category, style: const TextStyle(color: Color(0xFF8C7355), fontSize: 13)),
                          if (gift.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(gift.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.black54)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            _buildTextField(_customerNameCtrl, 'اسم العميل *', Icons.person_outline, required: true),
            const SizedBox(height: 12),
            _buildTextField(_customerPhoneCtrl, 'رقم هاتف العميل *', Icons.phone_outlined, required: true, type: TextInputType.phone),
            const SizedBox(height: 12),
            _buildTextField(_recipientNameCtrl, 'اسم المستلم *', Icons.card_giftcard_outlined, required: true),
            const SizedBox(height: 12),
            _buildTextField(_addressCtrl, 'عنوان التوصيل *', Icons.location_on_outlined, required: true, maxLines: 2),
            const SizedBox(height: 12),
            _buildTextField(_notesCtrl, 'رسالة الإهداء أو ملاحظات إضافية', Icons.edit_note_outlined, maxLines: 3),
            const SizedBox(height: 18),
            const Text('إرفاق صورة إضافية من هاتفك (اختياري)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF3E3021))),
            const SizedBox(height: 8),
            if (_customImage != null) ...[
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(_customImage!, height: 180, width: double.infinity, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => setState(() => _customImage = null),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickCustomImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('من المعرض'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7A5C38),
                      side: const BorderSide(color: Color(0xFFCBB89D)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickCustomImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('التقاط صورة'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7A5C38),
                      side: const BorderSide(color: Color(0xFFCBB89D)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _isSending ? null : _submitOrder,
                icon: _isSending
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.send_rounded),
                label: Text(_isSending ? 'جاري تجهيز الطلب...' : 'إرسال الطلب عبر واتساب'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1F7A52),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool required = false,
    TextInputType type = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF8C7355)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE6DCCA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE6DCCA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF9C7A4C), width: 1.5),
        ),
      ),
      validator: required
          ? (val) => (val == null || val.trim().isEmpty) ? 'هذا الحقل مطلوب' : null
          : null,
    );
  }
}
