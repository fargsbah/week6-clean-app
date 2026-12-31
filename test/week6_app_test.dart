import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:week6_clean_app/core/errors/api_error_handler.dart';
import 'package:week6_clean_app/core/errors/failures.dart';
import 'package:week6_clean_app/features/auth/data/models/auth_tokens_model.dart';
import 'package:week6_clean_app/features/categories/data/models/category_model.dart';
import 'package:week6_clean_app/features/categories/domain/entities/category.dart';
import 'package:week6_clean_app/features/categories/domain/repositories/categories_repository.dart';
import 'package:week6_clean_app/features/categories/domain/usecases/category_usecases.dart';
import 'package:week6_clean_app/features/categories/presentation/controllers/categories_controller.dart';
import 'package:dio/dio.dart';

/// Repository وهمي للاختبارات — يحاكي الـ API بدون شبكة.
class FakeCategoriesRepository implements CategoriesRepository {
  List<Category> stored;

  FakeCategoriesRepository(this.stored);

  @override
  Future<List<Category>> getCategories() async => List.of(stored);

  @override
  Future<Category> createCategory(String name) async {
    final created = Category(id: 9999, name: name);
    stored = [created, ...stored];
    return created;
  }

  @override
  Future<void> updateCategory(int id, String name) async {
    stored = [
      for (final c in stored)
        if (c.id == id) c.copyWith(name: name) else c,
    ];
  }

  @override
  Future<void> deleteCategory(int id) async {
    stored = stored.where((c) => c.id != id).toList();
  }
}

void main() {
  group('CategoryModel.fromJson (real API shape)', () {
    test('parses {id, name, createAt} from the live API', () {
      final model = CategoryModel.fromJson({
        'id': 1043,
        'name': 'Week6 Test Category',
        'createAt': '0001-01-01T00:00:00',
      });
      expect(model.id, 1043);
      expect(model.name, 'Week6 Test Category');
      expect(model.createAt, isNotNull);
    });

    test('toCreateJson sends id=0 and name only', () {
      final model = CategoryModel(id: 0, name: 'قسم جديد');
      expect(model.toCreateJson(), {'id': 0, 'name': 'قسم جديد'});
    });
  });

  group('AuthTokensModel.fromJson (ASP.NET Identity shape)', () {
    test('parses accessToken / refreshToken / expiresIn', () {
      final model = AuthTokensModel.fromJson({
        'tokenType': 'Bearer',
        'accessToken': 'abc.def.ghi',
        'expiresIn': 3600,
        'refreshToken': 'refresh-123',
      });
      expect(model.accessToken, 'abc.def.ghi');
      expect(model.refreshToken, 'refresh-123');
      expect(model.expiresIn, 3600);
    });
  });

  group('ApiErrorHandler', () {
    test('maps 401 to AuthFailure', () {
      final request = RequestOptions(path: '/api/Categories');
      final failure = ApiErrorHandler.handle(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: request,
            statusCode: 401,
          ),
        ),
      );
      expect(failure, isA<AuthFailure>());
      expect(failure.statusCode, 401);
    });

    test('extracts validation messages from ProblemDetails', () {
      final request = RequestOptions(path: '/register');
      final failure = ApiErrorHandler.handle(
        DioException(
          requestOptions: request,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: request,
            statusCode: 400,
            data: {
              'errors': {
                'Password': ['كلمة المرور ضعيفة'],
              },
            },
          ),
        ),
      );
      expect(failure.message, contains('كلمة المرور ضعيفة'));
    });

    test('maps connection error to NetworkFailure', () {
      final request = RequestOptions(path: '/api/Categories');
      final failure = ApiErrorHandler.handle(
        DioException(
          requestOptions: request,
          type: DioExceptionType.connectionError,
        ),
      );
      expect(failure, isA<NetworkFailure>());
    });
  });

  group('CategoriesController with fake repository', () {
    late FakeCategoriesRepository fakeRepo;
    late CategoriesController controller;

    setUp(() {
      fakeRepo = FakeCategoriesRepository([
        const Category(id: 1, name: 'قسم أ'),
        const Category(id: 2, name: 'قسم ب'),
      ]);
      controller = CategoriesController(
        getCategoriesUseCase: GetCategoriesUseCase(fakeRepo),
        createCategoryUseCase: CreateCategoryUseCase(fakeRepo),
        updateCategoryUseCase: UpdateCategoryUseCase(fakeRepo),
        deleteCategoryUseCase: DeleteCategoryUseCase(fakeRepo),
      );
    });

    Future<void> pumpApp(WidgetTester tester) async {
      Get.testMode = true;
      await tester.pumpWidget(
        const GetMaterialApp(home: Scaffold(body: SizedBox.shrink())),
      );
    }

    testWidgets('fetchCategories loads list into observable', (tester) async {
      await pumpApp(tester);
      await tester.runAsync(() async {
        await controller.fetchCategories();
      });
      expect(controller.categories.length, 2);
      expect(controller.errorMessage.value, isNull);
    });

    testWidgets('addCategory inserts created category at top', (tester) async {
      await pumpApp(tester);
      await tester.runAsync(() async {
        await controller.fetchCategories();
        final ok = await controller.addCategory('قسم جديد');
        expect(ok, isTrue);
      });
      expect(controller.categories.first.name, 'قسم جديد');
    });

    testWidgets('updateCategory updates name in list', (tester) async {
      await pumpApp(tester);
      late bool ok;
      late int targetId;
      await tester.runAsync(() async {
        await controller.fetchCategories();
        final target = controller.categories.first;
        targetId = target.id;
        ok = await controller.updateCategory(target, 'اسم معدل');
      });
      expect(ok, isTrue);
      expect(
        controller.categories.firstWhere((c) => c.id == targetId).name,
        'اسم معدل',
      );
    });

    testWidgets('deleteCategory removes item from list', (tester) async {
      await pumpApp(tester);
      late bool ok;
      late int targetId;
      await tester.runAsync(() async {
        await controller.fetchCategories();
        final target = controller.categories.first;
        targetId = target.id;
        ok = await controller.deleteCategory(target);
      });
      expect(ok, isTrue);
      expect(controller.categories.any((c) => c.id == targetId), isFalse);
    });
  });
}
