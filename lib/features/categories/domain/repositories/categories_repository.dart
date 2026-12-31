import '../entities/category.dart';

/// عقد طبقة الـ Domain للأقسام (CRUD كامل).
abstract class CategoriesRepository {
  Future<List<Category>> getCategories();

  Future<Category> createCategory(String name);

  Future<void> updateCategory(int id, String name);

  Future<void> deleteCategory(int id);
}
