/// كيان Domain للقسم كما يرجع من الـ API.
/// الـ API يرجع: { id, name, createAt }
class Category {
  final int id;
  final String name;
  final DateTime? createAt;

  const Category({required this.id, required this.name, this.createAt});

  Category copyWith({int? id, String? name, DateTime? createAt}) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      createAt: createAt ?? this.createAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name;

  @override
  int get hashCode => Object.hash(id, name);
}
