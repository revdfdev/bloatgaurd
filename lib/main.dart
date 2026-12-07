// GetMaterialApp (get ^4.7.3) uses flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/core/theme/theme_service.dart';
import 'app/core/translations/app_translations.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/device_service.dart';
import 'app/services/prefs_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefsService = await PrefsService.init();
  Get.put<PrefsService>(prefsService, permanent: true);
  Get.put<ThemeService>(ThemeService(), permanent: true);
  Get.put<DeviceService>(DeviceService(), permanent: true);
  runApp(const BloatGuardApp());
}

class BloatGuardApp extends StatelessWidget {
  const BloatGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService.to;
    final initialRoute = Get.isRegistered<PrefsService>() &&
            PrefsService.to.onboardingCompleted
        ? AppRoutes.home
        : AppPages.initial;

    return Obx(() {
      final theme = themeService.activeThemeData;
      final isDark = themeService.currentInfo.isDark;
      return GetMaterialApp(
        title: 'BloatGuard',
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: theme,
        themeMode: themeService.isFollowingSystem
            ? ThemeMode.system
            : (isDark ? ThemeMode.dark : ThemeMode.light),
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        fallbackLocale: const Locale('en', 'US'),
        initialRoute: initialRoute,
        getPages: AppPages.pages,
      );
    });
  }
}
