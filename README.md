# واجب الأسبوع السادس — تطبيق Flutter بالمعمارية النظيفة

تطبيق Flutter يتصل بالـ API على `http://testapi13.runasp.net` باستخدام GetX و Dio و GetStorage،
وينفّذ المصادقة وعمليات الأقسام مع حماية المسارات وحالات واجهة تفاعلية.

## ما تم تنفيذه

| المتطلب | التنفيذ |
|---|---|
| `TokenStorageService` بـ GetStorage و `DioClient` مع `AuthInterceptor` و `ApiErrorHandler` | `lib/core/services/token_storage_service.dart` يحفظ التوكن وتاريخ الانتهاء والبريد. `lib/core/network/dio_client.dart` ينشئ عميل Dio المركزي. `AuthInterceptor` يرفق التوكن بكل طلب ويجدّده عند 401 عبر `/refresh` ثم يعيد الطلب. `ApiErrorHandler` يحوّل أخطاء Dio إلى رسائل واضحة. |
| شاشتا `/register` و `/login` وحفظ التوكن وحماية المسار بـ `AuthGuardMiddleware` | شاشتا تسجيل دخول وإنشاء حساب في `lib/features/auth`. بعد الدخول تُحفظ التوكنات محلياً، والـ Middleware يمنع فتح شاشة الأقسام بدون جلسة صالحة. |
| CRUD كامل للأقسام `/api/Categories` | عرض القائمة وإضافة قسم وتعديل اسمه وحذفه في `lib/features/categories`، مع حوار تأكيد قبل الحذف. |
| واجهة تفاعلية بـ Obx وحالات التحميل والخطأ والفراغ والسحب للتحديث | القائمة مبنية بـ `Obx` وتشمل مؤشر تحميل وحالة خطأ مع إعادة محاولة وحالة فراغ و `RefreshIndicator`. لقطات الشاشات في مجلد `screenshots`. |

## هيكل المشروع

```
lib/
  main.dart
  app/
    bindings/        حقن التبعيات للخدمات الأساسية
    middlewares/     AuthGuardMiddleware
    routes/          تعريف المسارات
  core/
    constants/       عنوان الـ API والمسارات
    errors/          Failure و ApiErrorHandler
    network/         DioClient و AuthInterceptor
    services/        TokenStorageService
    theme/
    utils/
  features/
    auth/            المصادقة: domain ثم data ثم presentation
    categories/      الأقسام: domain ثم data ثم presentation
```

التشغيل:

```bash
flutter pub get
flutter run
flutter test
```

كلمة المرور عند إنشاء حساب جديد يجب أن تحتوي على حرف صغير وكبير ورقم ورمز خاص، مثل `Week6@12345`، لأن الخادم يرفض كلمات المرور الضعيفة.

## لقطات الشاشات

- `screenshots/01-login.png` — شاشة تسجيل الدخول
- `screenshots/02-register.png` — شاشة إنشاء حساب جديد
- `screenshots/03-categories-list-after-add.png` — قائمة الأقسام
- `screenshots/04-add-category-dialog.png` — إضافة قسم
- `screenshots/05-edit-category-dialog.png` — تعديل قسم
- `screenshots/06-delete-confirm-dialog.png` — تأكيد حذف قسم
