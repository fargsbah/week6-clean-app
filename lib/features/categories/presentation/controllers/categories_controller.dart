import 'package:get/get.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../domain/entities/category.dart';
import '../../domain/usecases/category_usecases.dart';

/// Controller الأقسام: قائمة، إضافة، تعديل، حذف — مع حالات
/// التحميل والخطأ والفراغ عبر Obx.
class CategoriesController extends GetxController {
  CategoriesController({
    required this.getCategoriesUseCase,
    required this.createCategoryUseCase,
    required this.updateCategoryUseCase,
    required this.deleteCategoryUseCase,
  });

  final GetCategoriesUseCase getCategoriesUseCase;
  final CreateCategoryUseCase createCategoryUseCase;
  final UpdateCategoryUseCase updateCategoryUseCase;
  final DeleteCategoryUseCase deleteCategoryUseCase;

  final categories = <Category>[].obs;
  final isLoading = false.obs;
  final isRefreshing = false.obs;
  final errorMessage = RxnString();
  final busyCategoryIds = <int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  bool get isBusy => isLoading.value || isRefreshing.value;

  Future<void> fetchCategories() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final result = await getCategoriesUseCase();
      categories.assignAll(result);
    } on Failure catch (failure) {
      errorMessage.value = failure.message;
    } catch (_) {
      errorMessage.value = 'حدث خطأ غير متوقع أثناء تحميل الأقسام';
    } finally {
      isLoading.value = false;
    }
  }

  /// السحب للتحديث (Pull-to-Refresh).
  Future<void> refreshCategories() async {
    isRefreshing.value = true;
    errorMessage.value = null;
    try {
      final result = await getCategoriesUseCase();
      categories.assignAll(result);
    } on Failure catch (failure) {
      errorMessage.value = failure.message;
      AppSnackbar.show('تعذّر التحديث', failure.message, isError: true);
    } catch (_) {
      errorMessage.value = 'حدث خطأ غير متوقع أثناء تحديث الأقسام';
    } finally {
      isRefreshing.value = false;
    }
  }

  Future<bool> addCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    try {
      final created = await createCategoryUseCase(trimmed);
      // الـ API قد يرجع id=0 في بعض الحالات؛ عندها نعيد التحميل من الخادم.
      if (created.id != 0) {
        categories.insert(0, created);
      } else {
        await fetchCategories();
      }
      AppSnackbar.show('تمت الإضافة', 'تمت إضافة القسم "$trimmed" بنجاح');
      return true;
    } on Failure catch (failure) {
      _showError('تعذّرت الإضافة', failure.message);
      return false;
    } catch (_) {
      _showError('خطأ', 'حدث خطأ غير متوقع أثناء الإضافة');
      return false;
    }
  }

  Future<bool> updateCategory(Category category, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || trimmed == category.name) return false;
    busyCategoryIds.add(category.id);
    try {
      await updateCategoryUseCase(category.id, trimmed);
      final index = categories.indexWhere((c) => c.id == category.id);
      if (index >= 0) {
        categories[index] = category.copyWith(name: trimmed);
        categories.refresh();
      }
      AppSnackbar.show('تم التعديل', 'تم تحديث اسم القسم إلى "$trimmed"');
      return true;
    } on Failure catch (failure) {
      _showError('تعذّر التعديل', failure.message);
      return false;
    } catch (_) {
      _showError('خطأ', 'حدث خطأ غير متوقع أثناء التعديل');
      return false;
    } finally {
      busyCategoryIds.remove(category.id);
    }
  }

  Future<bool> deleteCategory(Category category) async {
    busyCategoryIds.add(category.id);
    try {
      await deleteCategoryUseCase(category.id);
      categories.removeWhere((c) => c.id == category.id);
      AppSnackbar.show('تم الحذف', 'تم حذف القسم "${category.name}"');
      return true;
    } on Failure catch (failure) {
      _showError('تعذّر الحذف', failure.message);
      return false;
    } catch (_) {
      _showError('خطأ', 'حدث خطأ غير متوقع أثناء الحذف');
      return false;
    } finally {
      busyCategoryIds.remove(category.id);
    }
  }

  void _showError(String title, String message) {
    AppSnackbar.show(title, message, isError: true);
  }
}
