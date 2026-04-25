import 'package:e_commerce_shop/core/cache/cache_helper.dart';
import 'package:e_commerce_shop/core/cache/cache_data.dart';
import 'package:e_commerce_shop/core/cache/cache_keys.dart';
import 'package:e_commerce_shop/core/translation/translation_helper.dart';
import 'package:e_commerce_shop/core/utils/app_colors.dart';
import 'package:e_commerce_shop/features/splash/views/splash_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper.init();
  await TranslationHelper.setLanguage();

  try {
    runApp(const MyApp());
  } catch (e, s) {
    print("🔥 Exception: $e");
    print("📌 StackTrace: $s");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      theme: ThemeData(colorSchemeSeed: AppColors.loginbtn),
      debugShowCheckedModeBanner: false,
      translations: TranslationHelper(),
      locale: Locale(CacheData.lang ?? CacheKeys.keyEN),
      fallbackLocale: const Locale('en'),
      home: SplashView(),
    );
  }
}