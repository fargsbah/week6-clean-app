import 'package:get/get.dart';

import '../../core/network/dio_client.dart';
import '../../core/services/token_storage_service.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';
import '../../features/categories/data/datasources/categories_remote_data_source.dart';
import '../../features/categories/data/repositories/categories_repository_impl.dart';
import '../../features/categories/domain/repositories/categories_repository.dart';
import '../../features/categories/domain/usecases/category_usecases.dart';
import '../../features/categories/presentation/controllers/categories_controller.dart';

/// ربط التهيئة الأولي: يسجّل الخدمات الأساسية (TokenStorage, Dio)
/// والـ Controllers المشتركة طوال عمر التطبيق.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // --- Core services ---
    Get.put<TokenStorageService>(TokenStorageService(), permanent: true);

    final tokenStorage = Get.find<TokenStorageService>();
    final dioClient =
        Get.put<DioClient>(DioClient(tokenStorage), permanent: true);
    final dio = dioClient.dio;

    // --- Auth feature ---
    Get.put<AuthRemoteDataSource>(AuthRemoteDataSourceImpl(dio));
    Get.put<AuthRepository>(
      AuthRepositoryImpl(
        Get.find<AuthRemoteDataSource>(),
        tokenStorage,
      ),
    );

    Get.put<AuthController>(
      AuthController(
        loginUseCase: LoginUseCase(Get.find<AuthRepository>()),
        registerUseCase: RegisterUseCase(Get.find<AuthRepository>()),
        logoutUseCase: LogoutUseCase(Get.find<AuthRepository>()),
        tokenStorage: tokenStorage,
      ),
      permanent: true,
    );

    // --- Categories feature (repository + usecases) ---
    Get.put<CategoriesRemoteDataSource>(
      CategoriesRemoteDataSourceImpl(dio),
    );
    Get.put<CategoriesRepository>(
      CategoriesRepositoryImpl(Get.find<CategoriesRemoteDataSource>()),
    );
  }
}

/// ربط شاشة الأقسام: يُنشئ الـ Controller عند فتح الشاشة.
class CategoriesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoriesController>(
      () => CategoriesController(
        getCategoriesUseCase:
            GetCategoriesUseCase(Get.find<CategoriesRepository>()),
        createCategoryUseCase:
            CreateCategoryUseCase(Get.find<CategoriesRepository>()),
        updateCategoryUseCase:
            UpdateCategoryUseCase(Get.find<CategoriesRepository>()),
        deleteCategoryUseCase:
            DeleteCategoryUseCase(Get.find<CategoriesRepository>()),
      ),
    );
  }
}
