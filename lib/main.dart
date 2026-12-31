import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/bindings/initial_binding.dart';
import 'app/routes/app_pages.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة GetStorage قبل أي استخدام (حفظ التوكن).
  await GetStorage.init();

  runApp(const Week6App());
}

class Week6App extends StatelessWidget {
  const Week6App({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Week6 Categories',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initialRoute,
      getPages: AppPages.routes,
      defaultTransition: Transition.fadeIn,
      locale: const Locale('ar'),
      fallbackLocale: const Locale('ar'),
    );
  }
}
