import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app/bindings/initial_binding.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/auth_service.dart';
import 'app/data/local/product_local_datasource.dart';
import 'app/data/local/storage_service.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi locale Indonesia untuk format tanggal.
  await initializeDateFormatting('id_ID', null);
  Intl.defaultLocale = 'id_ID';

  // Inisialisasi Firebase sebelum menggunakan FirebaseAuth dan Firestore.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Inisialisasi SharedPreferences dan Hive CE.
  final storageService = await Get.putAsync(
    () => StorageService().init(),
    permanent: true,
  );

  // Inisialisasi Firebase Authentication.
  await Get.putAsync(() => AuthService().init(), permanent: true);

  // Daftarkan local data source setelah Hive siap.
  Get.put<ProductLocalDataSource>(
    ProductLocalDataSourceImpl(),
    permanent: true,
  );

  runApp(
    GetMaterialApp(
      title: 'TechMart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: storageService.themeMode,
      initialRoute: AppPages.INITIAL,
      initialBinding: InitialBinding(),
      getPages: AppPages.routes,
    ),
  );
}
