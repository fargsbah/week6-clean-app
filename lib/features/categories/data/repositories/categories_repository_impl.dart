import 'package:dio/dio.dart';

import '../../../../core/errors/api_error_handler.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/categories_repository.dart';
import '../datasources/categories_remote_data_source.dart';

/// التنفيذ الفعلي لعقد [CategoriesRepository].
class CategoriesRepositoryImpl implements CategoriesRepository {
  final CategoriesRemoteDataSource remoteDataSource;

  const CategoriesRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Category>> getCategories() async {
    try {
      return await remoteDataSource.getCategories();
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<Category> createCategory(String name) async {
    try {
      return await remoteDataSource.createCategory(name);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<void> updateCategory(int id, String name) async {
    try {
      await remoteDataSource.updateCategory(id, name);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  @override
  Future<void> deleteCategory(int id) async {
    try {
      await remoteDataSource.deleteCategory(id);
    } on DioException catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}
