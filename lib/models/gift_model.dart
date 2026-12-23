class GiftItem {
  final String id;
  final String title;
  final String category;
  final String imagePath;
  final bool isAsset;
  final String description;

  GiftItem({
    required this.id,
    required this.title,
    required this.category,
    required this.imagePath,
    required this.isAsset,
    this.description = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'imagePath': imagePath,
        'isAsset': isAsset,
        'description': description,
      };

  factory GiftItem.fromJson(Map<String, dynamic> json) => GiftItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String? ?? 'هدايا منوعة',
        imagePath: json['imagePath'] as String,
        isAsset: json['isAsset'] as bool? ?? false,
        description: json['description'] as String? ?? '',
      );
}
