import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:badgemagic/providers/font_provider.dart';
import 'package:badgemagic/providers/badge_scan_provider.dart';
import 'package:badgemagic/providers/inline_image_provider.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:get_it/get_it.dart';

final GetIt getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<InlineImageProvider>(() => InlineImageProvider());
  getIt.registerLazySingleton<FontProvider>(() => FontProvider());
  getIt.registerLazySingleton<CustomFontProvider>(() => CustomFontProvider());
  getIt.registerLazySingleton<BadgeScanProvider>(() => BadgeScanProvider());
  getIt.registerLazySingleton<LocalizationService>(() => LocalizationService());
  getIt.registerLazySingleton<TextSizeProvider>(() => TextSizeProvider());
}
