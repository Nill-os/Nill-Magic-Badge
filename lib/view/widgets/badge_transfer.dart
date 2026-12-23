import 'dart:io' show Platform;

import 'package:badgemagic/badge_effect/flash_effect.dart';
import 'package:badgemagic/badge_effect/invert_led_effect.dart';
import 'package:badgemagic/badge_effect/marquee_effect.dart';
import 'package:badgemagic/constants.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/others/toast_utils.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/providers/badge_message_provider.dart'
    hide modeValueMap, speedMap;
import 'package:badgemagic/providers/inline_image_provider.dart';
import 'package:badgemagic/providers/speed_dial_provider.dart';
import 'package:badgemagic/providers/usb_transfer_provider.dart';
import 'package:badgemagic/theme/app_radius.dart';
import 'package:badgemagic/view/widgets/ble_progress_dialog.dart';
import 'package:badgemagic/view/widgets/ble_progress_dialog_controller.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BadgeTransfer {
  final AnimationBadgeProvider animationProvider;
  final SpeedDialProvider speedDialProvider;
  final InlineImageProvider inlineImageProvider;
  final BadgeMessageProvider badgeData = BadgeMessageProvider();

  BadgeTransfer({
    required this.animationProvider,
    required this.speedDialProvider,
    required this.inlineImageProvider,
  });

  TextEditingController get inlineImageController =>
      inlineImageProvider.getController();

  Future<void> start(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final isUsbEnabled = prefs.getBool('usb_transfer_enabled') ?? false;

    if (!context.mounted) return;

    if (isUsbEnabled) {
      _showTransferBottomSheet(context);
    } else {
      await _showBleTransferDialog(context);
    }
  }

  Future<void> _showBleTransferDialog(BuildContext context) async {
    final bleDialogController = GetIt.instance<BleDialogController>();
    final l10n = GetIt.instance.get<LocalizationService>().l10n;
    bleDialogController.update(
        BleDialogStatus.searching, l10n.searchingDeviceBLE);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return ValueListenableBuilder<BleDialogStatus>(
          valueListenable: bleDialogController.status,
          builder: (context, status, _) {
            return ValueListenableBuilder<double>(
              valueListenable: bleDialogController.progress,
              builder: (context, progress, _) {
                return ValueListenableBuilder<String>(
                  valueListenable: bleDialogController.message,
                  builder: (context, message, _) {
                    return BleProgressDialog(
                      status: status,
                      progress: progress,
                      message: message,
                    );
                  },
                );
              },
            );
          },
        );
      },
    );

    try {
      await animationProvider.handleAnimationTransfer(
        badgeData: badgeData,
        inlineImageProvider: inlineImageProvider,
        speedDialProvider: speedDialProvider,
        flash: animationProvider.isEffectActive(FlashEffect()),
        marquee: animationProvider.isEffectActive(MarqueeEffect()),
        invert: animationProvider.isEffectActive(InvertLEDEffect()),
        context: context,
      );
    } catch (error) {
      bleDialogController.update(
        BleDialogStatus.error,
        l10n.unknownError,
      );
      await Future.delayed(const Duration(milliseconds: 2000));
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _sendViaUsb(UsbTransferProvider usbProvider) async {
    final l10n = GetIt.instance.get<LocalizationService>().l10n;
    final int aniIndex = animationProvider.getAnimationIndex() ?? 0;

    List<int>? generatedData;
    if (animationProvider.isGifActive || aniIndex >= 9) {
      generatedData = await animationProvider.generateAnimationUsbPayload(
        badgeData,
        speedDialProvider.getOuterValue(),
      );
      if (generatedData == null || generatedData.isEmpty) {
        ToastUtils().showErrorToast(l10n.couldNotGenerateAnimationData);
        return;
      }
    } else {
      generatedData = await animationProvider.generateLegacyPayload(
        text: inlineImageController.text,
        flash: animationProvider.isEffectActive(FlashEffect()),
        marquee: animationProvider.isEffectActive(MarqueeEffect()),
        invert: animationProvider.isEffectActive(InvertLEDEffect()),
        speed: speedDialProvider.getOuterValue(),
        badgeData: badgeData,
      );
      if (generatedData == null || generatedData.isEmpty) {
        ToastUtils().showErrorToast(l10n.pleaseEnterMessage);
        return;
      }
    }

    try {
      ToastUtils().showToast(l10n.searchingUsbBadge);
      bool connected = false;
      const int maxAttempts = 40;
      for (int attempt = 0; attempt < maxAttempts; attempt++) {
        connected = await usbProvider.connectHid(silent: true);
        if (connected) break;
        if (attempt < maxAttempts - 1) {
          await Future.delayed(const Duration(milliseconds: 300));
        }
      }

      if (!connected) {
        ToastUtils().showErrorToast(l10n.noUsbBadgeFound);
        return;
      }

      final success = await usbProvider.writeBytes(generatedData, silent: true);
      if (success) {
        ToastUtils().showToast(l10n.usbTransferSuccess);
      } else {
        ToastUtils().showErrorToast(l10n.usbTransferFailed);
      }
    } catch (e) {
      debugPrint("Error USB: $e");
      ToastUtils().showErrorToast(l10n.usbTransferError);
    }
  }

  void _showTransferBottomSheet(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFA0E141E),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.large.r)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                top: 20.h,
                bottom:
                    MediaQuery.of(bottomSheetContext).viewInsets.bottom + 20.h,
                left: 16.w,
                right: 16.w,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: colorBorder,
                      borderRadius: BorderRadius.circular(AppRadius.small.r),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    "Choose Transfer Method",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: colorTextStrong,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Consumer<UsbTransferProvider>(
                    builder: (context, usbProvider, _) {
                      Widget option({
                        required String label,
                        required IconData icon,
                        required Color color,
                        required Future<void> Function() onTap,
                      }) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: onTap,
                              child: Container(
                                width: 56.w,
                                height: 56.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: color.withValues(alpha: 0.1),
                                  border: Border.all(color: color, width: 2),
                                ),
                                child: Icon(icon, size: 24.w, color: color),
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              label,
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: colorTextStrong,
                              ),
                            ),
                          ],
                        );
                      }

                      final bool supportsUsb = Platform.isAndroid ||
                          Platform.isWindows ||
                          Platform.isLinux ||
                          Platform.isMacOS;

                      return Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 24.w,
                        runSpacing: 16.h,
                        children: [
                          option(
                            label: "Bluetooth",
                            icon: Icons.bluetooth,
                            color: colorPrimary,
                            onTap: () async {
                              Navigator.pop(bottomSheetContext);
                              _showBleTransferDialog(context);
                            },
                          ),
                          if (supportsUsb)
                            option(
                              label: "USB HID",
                              icon: Icons.usb,
                              color: colorPrimary,
                              onTap: () async {
                                Navigator.pop(bottomSheetContext);
                                await _sendViaUsb(usbProvider);
                              },
                            ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
