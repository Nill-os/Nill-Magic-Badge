import 'package:flutter_localizations/flutter_localizations.dart'
    as flutter_localizations;
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/providers/badge_scan_provider.dart';
import 'package:badgemagic/providers/font_provider.dart';
import 'package:badgemagic/providers/inline_image_provider.dart';
import 'package:badgemagic/providers/badge_settings_provider.dart';
import 'package:badgemagic/providers/pixel_emoji_provider.dart';
import 'package:badgemagic/providers/service_locator.dart';
import 'package:badgemagic/providers/speed_dial_provider.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:badgemagic/providers/usb_transfer_provider.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/l10n/app_localizations.dart';
import 'package:badgemagic/view/home_screen.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home screen renders on a phone without layout errors',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    setupLocator();
    await getIt<LocalizationService>().init(const Locale('en'));
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final animation = AnimationBadgeProvider();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<InlineImageProvider>(
            create: (_) =>
                getIt<InlineImageProvider>()..isCacheInitialized = true),
        ChangeNotifierProvider(create: (_) => getIt<FontProvider>()),
        ChangeNotifierProvider(create: (_) => getIt<BadgeScanProvider>()),
        ChangeNotifierProvider.value(value: animation),
        ChangeNotifierProvider(create: (_) => SpeedDialProvider(animation)),
        ChangeNotifierProvider(create: (_) => UsbTransferProvider()),
        ChangeNotifierProvider.value(value: getIt<TextSizeProvider>()),
        ChangeNotifierProvider(create: (_) => PixelEmojiProvider()),
        ChangeNotifierProvider(create: (_) => BadgeSettingsProvider()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        builder: (_, __) => MaterialApp(localizationsDelegates: [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
          ...flutter_localizations.GlobalMaterialLocalizations.delegates,
        ], home: const HomeScreen()),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.text('W'), findsOneWidget);
    expect(find.byTooltip('Image to badge'), findsOneWidget);
    animation.stopAllAnimations();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
