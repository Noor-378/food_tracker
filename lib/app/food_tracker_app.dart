import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'bindings/initial_binding.dart';
import 'localization/app_language.dart';
import 'localization/app_translations.dart';
import 'routes/app_pages.dart';
import 'theme/app_theme.dart';

class FoodTrackerApp extends StatelessWidget {
  const FoodTrackerApp({super.key, required this.initialBinding});

  final InitialBinding initialBinding;

  @override
  Widget build(BuildContext context) {
    final settings = initialBinding.settings;
    return GetMaterialApp(
      onGenerateTitle: (_) => 'app_title'.tr,
      debugShowCheckedModeBanner: false,
      initialBinding: initialBinding,
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      translations: AppTranslations(),
      locale: settings.language.locale,
      fallbackLocale: AppLanguage.english.locale,
      supportedLocales: AppLanguage.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.lightFor(settings.mainColor),
      darkTheme: AppTheme.darkFor(settings.mainColor),
      themeMode: settings.themeMode,
      defaultTransition: Transition.cupertino,
      builder: (context, child) => ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: SafeArea(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
