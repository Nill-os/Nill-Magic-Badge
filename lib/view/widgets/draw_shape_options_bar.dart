import 'package:badgemagic/constants.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/providers/draw_badge_provider.dart';
import 'package:badgemagic/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

class DrawShapeOptionsBar extends StatelessWidget {
  final DrawShape selectedShape;
  final ValueChanged<DrawShape> onSelect;
  final double iconSize;
  final double fontSize;

  const DrawShapeOptionsBar({
    super.key,
    required this.selectedShape,
    required this.onSelect,
    required this.iconSize,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = GetIt.instance.get<LocalizationService>().l10n;
    final shapes = [
      (DrawShape.freehand, Icons.gesture, l10n.free),
      (DrawShape.line, Icons.show_chart, 'Line'),
      (DrawShape.square, Icons.crop_square, l10n.square),
      (DrawShape.rectangle, Icons.rectangle_outlined, l10n.rectangle),
      (DrawShape.circle, Icons.circle_outlined, l10n.circle),
      (DrawShape.triangle, Icons.change_history, l10n.triangle),
      (DrawShape.fill, Icons.format_color_fill, 'Fill'),
    ];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: shapes.map((s) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: SizedBox(
                width: 64.w,
                child: Semantics(
                  label: s.$3,
                  child: _shapeCard(s.$1, s.$2, s.$3),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _shapeCard(DrawShape shape, IconData icon, String label) {
    final isSelected = selectedShape == shape;

    return ElevatedButton(
      onPressed: () => onSelect(shape),
      style: ElevatedButton.styleFrom(
        foregroundColor: isSelected ? colorOnPrimary : colorOnSurface,
        backgroundColor: isSelected ? colorPrimary : colorSurface,
        elevation: isSelected ? 2 : 1,
        side: BorderSide(color: isSelected ? colorPrimary : colorBorder),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium)),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        minimumSize: const Size(55, 40),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: iconSize * 0.9),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(fontSize: fontSize * 0.9),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
