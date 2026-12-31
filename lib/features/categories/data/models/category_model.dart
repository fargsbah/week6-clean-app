import '../../domain/entities/category.dart';

/// نموذج البيانات للقسم.
/// الـ API يرجع: { id: int, name: string, createAt: date-time }
class CategoryModel extends Category {
  const CategoryModel({
    required super.id,
    required super.name,
    super.createAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final rawDate = json['createAt'] ?? json['createdAt'];
    if (rawDate is String && rawDate.isNotEmpty) {
      parsedDate = DateTime.tryParse(rawDate);
    }
    return CategoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      createAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        if (createAt != null) 'createAt': createAt!.toIso8601String(),
      };

  /// جسم الإنشاء: الـ API يتجاهل createAt ويرجع 0001-01-01،
  /// لذلك نرسل الاسم فقط مع id=0.
  Map<String, dynamic> toCreateJson() => {
        'id': 0,
        'name': name,
      };
}
