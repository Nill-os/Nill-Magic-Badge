import 'dart:math' as math;

import 'package:badgemagic/constants.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

class BadgeActionButtons extends StatelessWidget {
  final Future<void> Function() onSave;
  final Future<void> Function() onTransfer;

  const BadgeActionButtons({
    super.key,
    required this.onSave,
    required this.onTransfer,
  });

  Widget _actionButton({
    required String label,
    required Future<void> Function() onTap,
    bool isPrimary = false,
  }) {
    final double height = math.min(50.h, 54.0);
    return SizedBox(
      height: height,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: isPrimary ? colorPrimary.withAlpha(20) : colorGlass,
          foregroundColor: isPrimary ? colorPrimary : colorOnSurface,
          elevation: 0,
          textStyle: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          side: BorderSide(
            color: isPrimary ? colorPrimary : colorGlassBorder,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = GetIt.instance.get<LocalizationService>().l10n;
    return Consumer<AnimationBadgeProvider>(
      builder: (context, animationProvider, _) {
        final showSave = !animationProvider.isSpecialAnimationSelected() &&
            !animationProvider.isGifActive &&
            animationProvider.imageHex == null;
        return Row(
          children: [
            if (showSave) ...[
              Expanded(
                child: _actionButton(
                  label: l10n.save,
                  onTap: onSave,
                ),
              ),
              SizedBox(width: 24.w),
            ],
            Expanded(
              child: _actionButton(
                label: l10n.transferButton,
                onTap: onTransfer,
                isPrimary: true,
              ),
            ),
          ],
        );
      },
    );
  }
}
