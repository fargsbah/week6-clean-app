import '../entities/category.dart';
import '../repositories/categories_repository.dart';

class GetCategoriesUseCase {
  final CategoriesRepository repository;
  const GetCategoriesUseCase(this.repository);

  Future<List<Category>> call() => repository.getCategories();
}

class CreateCategoryUseCase {
  final CategoriesRepository repository;
  const CreateCategoryUseCase(this.repository);

  Future<Category> call(String name) => repository.createCategory(name);
}

class UpdateCategoryUseCase {
  final CategoriesRepository repository;
  const UpdateCategoryUseCase(this.repository);

  Future<void> call(int id, String name) => repository.updateCategory(id, name);
}

class DeleteCategoryUseCase {
  final CategoriesRepository repository;
  const DeleteCategoryUseCase(this.repository);

  Future<void> call(int id) => repository.deleteCategory(id);
}
