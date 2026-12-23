import 'dart:ui';
import 'package:badgemagic/theme/color.dart';
import 'package:material_ui/material_ui.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? accentColor;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 14,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: colorGlass,
        border: Border.all(color: colorGlassBorder, width: 1),
        boxShadow: const [
          BoxShadow(color: Color(0x20000000), blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (accentColor != null)
              Container(height: 2, color: accentColor),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    colorGlassHighlight,
                    colorGlassHighlight.withAlpha(0),
                  ],
                ),
              ),
            ),
            Flexible(
              child: Padding(
                padding: padding ?? EdgeInsets.zero,
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuroraBackground extends StatelessWidget {
  final Widget child;

  const AuroraBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(color: colorSurface),
        ),
        Positioned(
          top: -80,
          left: -60,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colorPrimary.withAlpha(30),
                  colorTransparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 100,
          right: -80,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colorPurple.withAlpha(25),
                  colorTransparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -40,
          left: 60,
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colorPink.withAlpha(15),
                  colorTransparent,
                ],
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

BoxDecoration glassDecoration({double radius = 14, Color? accentBorder}) =>
    BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      color: colorGlass,
      border: Border.all(
        color: accentBorder ?? colorGlassBorder,
        width: 1,
      ),
    );
