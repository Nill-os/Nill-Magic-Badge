import 'dart:math' as math;

import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/providers/animation_builder_provider.dart';
import 'package:badgemagic/providers/auto_connect_provider.dart';
import 'package:badgemagic/providers/badge_share_provider.dart';
import 'package:badgemagic/providers/badge_template_provider.dart';
import 'package:badgemagic/providers/custom_font_provider.dart';
import 'package:badgemagic/providers/batch_slot_provider.dart';
import 'package:badgemagic/providers/badge_settings_provider.dart';
import 'package:badgemagic/providers/compose_provider.dart';
import 'package:badgemagic/providers/favorites_provider.dart';
import 'package:badgemagic/providers/font_provider.dart';
import 'package:badgemagic/providers/badge_scan_provider.dart';
import 'package:badgemagic/providers/badge_gallery_provider.dart';
import 'package:badgemagic/providers/home_widget_provider.dart';
import 'package:badgemagic/providers/badge_readback_provider.dart';
import 'package:badgemagic/providers/live_mode_provider.dart';
import 'package:badgemagic/providers/multiline_text_provider.dart';
import 'package:badgemagic/providers/notification_mirror_provider.dart';
import 'package:badgemagic/providers/party_mode_provider.dart';
import 'package:badgemagic/providers/pixel_emoji_provider.dart';
import 'package:badgemagic/providers/schedule_provider.dart';
import 'package:badgemagic/providers/send_history_provider.dart';
import 'package:badgemagic/providers/sensor_trigger_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/providers/inline_image_provider.dart';
import 'package:badgemagic/providers/speed_dial_provider.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:badgemagic/providers/usb_transfer_provider.dart';
import 'package:badgemagic/theme/app_radius.dart';
import 'package:badgemagic/view/about_us_screen.dart';
import 'package:badgemagic/view/animation_builder_screen.dart';
import 'package:badgemagic/view/compose_screen.dart';
import 'package:badgemagic/view/draw_badge_screen.dart';
import 'package:badgemagic/view/home_screen.dart';
import 'package:badgemagic/view/save_badge_screen.dart';
import 'package:badgemagic/view/saved_clipart_screen.dart';
import 'package:badgemagic/view/settings_screen.dart';
import 'package:badgemagic/view/widgets/ble_progress_dialog_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:badgemagic/others/globals.dart' as globals;
import 'package:badgemagic/others/localization_service.dart';

Future<void> main() async {
  setupLocator();
  WidgetsFlutterBinding.ensureInitialized();

  final localizationService = getIt<LocalizationService>();
  getIt.registerLazySingleton<BleDialogController>(() => BleDialogController());
  final saved = await localizationService.loadSavedLocale();
  appLocale.value = const Locale('en');
  await localizationService.init(appLocale.value ?? const Locale('en'));
  if (saved != null && saved.languageCode != 'en') {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      appLocale.value = saved;
      await localizationService.updateLocale(saved);
    });
  }

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider<InlineImageProvider>(
          create: (context) => getIt<InlineImageProvider>()),
      ChangeNotifierProvider<FontProvider>(
          create: (context) => getIt<FontProvider>()),
      ChangeNotifierProvider<BadgeScanProvider>(
        create: (_) => getIt<BadgeScanProvider>(),
      ),
      ChangeNotifierProvider<AnimationBadgeProvider>(
        create: (_) => AnimationBadgeProvider(),
      ),
      ChangeNotifierProvider<SpeedDialProvider>(
        create: (ctx) => SpeedDialProvider(ctx.read<AnimationBadgeProvider>()),
      ),
      ChangeNotifierProvider(create: (_) => UsbTransferProvider()),
      ChangeNotifierProvider<TextSizeProvider>.value(
          value: getIt<TextSizeProvider>()),
      ChangeNotifierProvider(create: (_) => AutoConnectProvider()),
      ChangeNotifierProvider(create: (_) => BadgeTemplateProvider()),
      ChangeNotifierProvider(create: (_) => BatchSlotProvider()),
      ChangeNotifierProvider(create: (_) => SendHistoryProvider()),
      ChangeNotifierProvider(create: (_) => FavoritesProvider()),
      ChangeNotifierProvider(create: (_) => LiveModeProvider()),
      ChangeNotifierProvider(create: (_) => PartyModeProvider()),
      ChangeNotifierProvider(create: (_) => ScheduleProvider()),
      ChangeNotifierProvider(create: (_) => BadgeShareProvider()),
      ChangeNotifierProvider(create: (_) => SensorTriggerProvider()),
      ChangeNotifierProvider(create: (_) => NotificationMirrorProvider()),
      ChangeNotifierProvider(create: (_) => BadgeGalleryProvider()),
      ChangeNotifierProvider(create: (_) => BadgeReadbackProvider()),
      ChangeNotifierProvider(create: (_) => HomeWidgetProvider()),
      ChangeNotifierProvider(create: (_) => MultilineTextProvider()),
      ChangeNotifierProvider(create: (_) => PixelEmojiProvider()),
      ChangeNotifierProvider(create: (_) => AnimationBuilderProvider()),
      ChangeNotifierProvider(create: (_) => ComposeProvider()),
      ChangeNotifierProvider(create: (_) => BadgeSettingsProvider()),
      ChangeNotifierProvider<CustomFontProvider>.value(
          value: getIt<CustomFontProvider>()),
    ],
    child: const MyApp(),
  ));
}

final ValueNotifier<Locale?> appLocale = ValueNotifier<Locale?>(null);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          _buildApp(context, constraints.biggest),
    );
  }

  Widget _buildApp(BuildContext context, Size window) {
    const double phoneMaxWidth = 480.0;
    const double phoneDiagonal = 859.0;
    const double minDesktopScale = 1.0;
    const double maxDesktopScale = 2.0;

    final double w =
        window.width.isFinite && window.width > 0 ? window.width : 360.0;
    final double h =
        window.height.isFinite && window.height > 0 ? window.height : 690.0;

    final Size designSize;
    if (w <= phoneMaxWidth) {
      designSize = const Size(360, 690);
    } else {
      final double scale = (math.sqrt(w * w + h * h) / phoneDiagonal)
          .clamp(minDesktopScale, maxDesktopScale);
      designSize = Size(w / scale, h / scale);
    }

    return ScreenUtilInit(
      designSize: designSize,
      builder: (context, child) {
        return ValueListenableBuilder<Locale?>(
          valueListenable: appLocale,
          builder: (context, locale, _) {
            if (locale != null) {
              getIt<LocalizationService>().updateLocale(locale);
            }
            return MaterialApp(
              scaffoldMessengerKey: globals.scaffoldMessengerKey,
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                brightness: Brightness.dark,
                colorSchemeSeed: colorPrimary,
                scaffoldBackgroundColor: colorSurface,
                useMaterial3: true,
                fontFamily: 'sans-serif',
                cardTheme: CardThemeData(
                  color: colorGlass,
                  surfaceTintColor: colorTransparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: colorGlassBorder, width: 1),
                  ),
                ),
                dialogTheme: DialogThemeData(
                  backgroundColor: const Color(0xFA0E141E),
                  surfaceTintColor: colorTransparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: colorGlassBorder, width: 1),
                  ),
                  actionsPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  titleTextStyle: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                    color: colorPrimary,
                  ),
                ),
                textButtonTheme: TextButtonThemeData(
                  style: TextButton.styleFrom(
                    foregroundColor: colorPrimary,
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                    padding: const EdgeInsets.all(15),
                  ),
                ),
                sliderTheme: SliderThemeData(
                  activeTrackColor: colorPrimary,
                  inactiveTrackColor: colorBorder,
                  thumbColor: colorPrimary,
                  overlayColor: colorPrimary.withAlpha(40),
                  trackHeight: 3,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                ),
                tabBarTheme: const TabBarThemeData(
                  labelColor: colorPrimary,
                  unselectedLabelColor: colorTextMuted,
                  indicatorColor: colorPrimary,
                  dividerColor: colorTransparent,
                ),
                drawerTheme: const DrawerThemeData(
                  backgroundColor: Color(0xFA0E141E),
                  surfaceTintColor: colorTransparent,
                ),
                bottomNavigationBarTheme: const BottomNavigationBarThemeData(
                  backgroundColor: Color(0xFA0E141E),
                  selectedItemColor: colorPrimary,
                  unselectedItemColor: colorTextMuted,
                ),
                dividerTheme: const DividerThemeData(color: colorBorder),
                iconTheme: const IconThemeData(color: colorTextMuted),
              ),
              locale: locale ?? const Locale('en'),
              localizationsDelegates: <LocalizationsDelegate<dynamic>>[
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
                ...flutter_localizations.GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: const [
                Locale('en'),
                Locale('hi'),
                Locale('it'),
                Locale('ru'),
                Locale('bn'),
              ],
              initialRoute: '/',
              routes: {
                '/': (context) => const HomeScreen(),
                '/drawBadge': (context) => const DrawBadge(),
                '/savedBadge': (context) => const SaveBadgeScreen(),
                '/savedClipart': (context) => const SavedClipartScreen(),
                '/aboutUs': (context) => const AboutUsScreen(),
                '/settings': (context) => const SettingsScreen(),
                '/animationBuilder': (context) =>
                    const AnimationBuilderScreen(),
                '/compose': (context) => const ComposeScreen(),
              },
            );
          },
        );
      },
    );
  }
}
