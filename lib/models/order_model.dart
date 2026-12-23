class GiftOrder {
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String recipientName;
  final String address;
  final String notes;
  final String? giftTitle;
  final String? giftImagePath;
  final bool? giftImageIsAsset;
  final String? customImagePath;
  final String createdAt;
  String status;

  GiftOrder({
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    required this.recipientName,
    required this.address,
    required this.notes,
    this.giftTitle,
    this.giftImagePath,
    this.giftImageIsAsset,
    this.customImagePath,
    required this.createdAt,
    this.status = 'قيد الانتظار',
  });

  Map<String, dynamic> toJson() => {
        'orderNumber': orderNumber,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'recipientName': recipientName,
        'address': address,
        'notes': notes,
        'giftTitle': giftTitle,
        'giftImagePath': giftImagePath,
        'giftImageIsAsset': giftImageIsAsset,
        'customImagePath': customImagePath,
        'createdAt': createdAt,
        'status': status,
      };

  factory GiftOrder.fromJson(Map<String, dynamic> json) => GiftOrder(
        orderNumber: json['orderNumber'] as String,
        customerName: json['customerName'] as String,
        customerPhone: json['customerPhone'] as String,
        recipientName: json['recipientName'] as String,
        address: json['address'] as String,
        notes: json['notes'] as String? ?? '',
        giftTitle: json['giftTitle'] as String?,
        giftImagePath: json['giftImagePath'] as String?,
        giftImageIsAsset: json['giftImageIsAsset'] as bool?,
        customImagePath: json['customImagePath'] as String?,
        createdAt: json['createdAt'] as String,
        status: json['status'] as String? ?? 'قيد الانتظار',
      );
}
