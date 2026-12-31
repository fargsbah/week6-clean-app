import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/widgets/app_states.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../domain/entities/category.dart';
import '../controllers/categories_controller.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_tile.dart';

class CategoriesPage extends GetView<CategoriesController> {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الأقسام'),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(() {
            final email = Get.isRegistered<AuthController>()
                ? Get.find<AuthController>().userEmail.value
                : '';
            if (email.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                'مرحباً، $email',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            );
          }),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCategory,
        icon: const Icon(Icons.add),
        label: const Text('قسم جديد'),
      ),
    );
  }

  Widget _buildBody() {
    return Obx(() {
      // حالة التحميل الأولى
      if (controller.isLoading.value && controller.categories.isEmpty) {
        return AppStates.loading(message: 'جارٍ تحميل الأقسام...');
      }

      // حالة الخطأ (مع قائمة سابقة نعرضها مع تنبيه)
      if (controller.errorMessage.value != null &&
          controller.categories.isEmpty) {
        return AppStates.error(
          controller.errorMessage.value!,
          onRetry: controller.fetchCategories,
        );
      }

      // حالة الفراغ
      if (controller.categories.isEmpty) {
        return AppStates.empty(
          message: 'لا توجد أقسام بعد.\nاضغط "قسم جديد" لإضافة أول قسم.',
          icon: Icons.folder_open_outlined,
          action: ElevatedButton.icon(
            onPressed: _addCategory,
            icon: const Icon(Icons.add),
            label: const Text('إضافة قسم'),
          ),
        );
      }

      // حالة البيانات + السحب للتحديث
      return RefreshIndicator(
        onRefresh: controller.refreshCategories,
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 8, bottom: 96),
          itemCount: controller.categories.length,
          itemBuilder: (context, index) {
            final category = controller.categories[index];
            final busy = controller.busyCategoryIds.contains(category.id);
            return CategoryTile(
              category: category,
              enabled: !busy,
              onEdit: () => _editCategory(category),
              onDelete: () => _confirmDelete(category),
            );
          },
        ),
      );
    });
  }

  Future<void> _addCategory() async {
    final name = await Get.dialog<String>(
      const CategoryFormDialog(title: 'إضافة قسم جديد'),
    );
    if (name != null && name.isNotEmpty) {
      await controller.addCategory(name);
    }
  }

  Future<void> _editCategory(Category category) async {
    final name = await Get.dialog<String>(
      CategoryFormDialog(
        title: 'تعديل القسم',
        initialName: category.name,
      ),
    );
    if (name != null && name.isNotEmpty) {
      await controller.updateCategory(category, name);
    }
  }

  Future<void> _confirmDelete(Category category) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('حذف القسم'),
        content: Text(
          'هل أنت متأكد من حذف قسم "${category.name}"؟\nلا يمكن التراجع عن هذا الإجراء.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteCategory(category);
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من حسابك؟'),
        actions: [
          TextButton(
            onPressed: () => Get.back<bool>(result: false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Get.back<bool>(result: true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );
    if (confirmed == true && Get.isRegistered<AuthController>()) {
      await Get.find<AuthController>().logout();
    }
  }
}
