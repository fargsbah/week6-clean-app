import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../models/category_model.dart';

/// مصدر بيانات الأقسام البعيد — عمليات CRUD كاملة على `/api/Categories`.
abstract class CategoriesRemoteDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel> createCategory(String name);
  Future<void> updateCategory(int id, String name);
  Future<void> deleteCategory(int id);
}

class CategoriesRemoteDataSourceImpl implements CategoriesRemoteDataSource {
  final Dio dio;
  const CategoriesRemoteDataSourceImpl(this.dio);

  @override
  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await dio.get<dynamic>(ApiConstants.categoriesEndpoint);
      final data = response.data;
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(CategoryModel.fromJson)
            .toList();
      }
      return const [];
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<CategoryModel> createCategory(String name) async {
    try {
      final model = CategoryModel(id: 0, name: name);
      final response = await dio.post<Map<String, dynamic>>(
        ApiConstants.categoriesEndpoint,
        data: model.toCreateJson(),
      );
      final data = response.data;
      if (data != null) return CategoryModel.fromJson(data);
      return model;
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<void> updateCategory(int id, String name) async {
    try {
      await dio.put<void>(
        ApiConstants.categoryByIdEndpoint(id),
        data: {'id': id, 'name': name},
      );
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      await dio.delete<void>(ApiConstants.categoryByIdEndpoint(id));
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
