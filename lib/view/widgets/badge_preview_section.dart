import 'package:badgemagic/constants.dart';
import 'package:badgemagic/providers/text_size_provider.dart';
import 'package:badgemagic/theme/app_radius.dart';
import 'package:badgemagic/view/widgets/animated_badge.dart';
import 'package:badgemagic/view/widgets/badge_text_input_field.dart';
import 'package:badgemagic/view/widgets/emoji_picker_grid.dart';
import 'package:badgemagic/view/widgets/text_size_selector.dart';
import 'package:badgemagic/view/widgets/vector_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class BadgePreviewSection extends StatelessWidget {
  static const double _badgePreviewMaxWidth = 560;

  final Key textFieldKey;
  final TextEditingController controller;
  final bool showClipartPicker;
  final ScrollController clipartScrollController;
  final VoidCallback onPrefixToggle;
  final VoidCallback onFontChanged;
  final VoidCallback onTextSizeChanged;
  final VoidCallback onPickImage;

  const BadgePreviewSection({
    super.key,
    required this.textFieldKey,
    required this.controller,
    required this.showClipartPicker,
    required this.clipartScrollController,
    required this.onPrefixToggle,
    required this.onFontChanged,
    required this.onTextSizeChanged,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _badgePreviewMaxWidth),
            child: const AnimationBadge(),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: BadgeTextInputField(
                key: textFieldKey,
                controller: controller,
                onPrefixToggle: onPrefixToggle,
                onFontChanged: onFontChanged,
              ),
            ),
            IconButton(
              tooltip: 'Image to badge',
              onPressed: onPickImage,
              icon: const Icon(Icons.add_photo_alternate_outlined,
                  color: colorPrimary),
            ),
            SizedBox(width: 8.w),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Visibility(
            visible: showClipartPicker,
            child: Container(
              constraints: BoxConstraints(maxHeight: showClipartPicker ? 160.h : 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: colorGlass,
                border: Border.all(color: colorGlassBorder, width: 1),
              ),
              margin: EdgeInsets.symmetric(horizontal: 15.w, vertical: 8.h),
              padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
              child: Scrollbar(
                controller: clipartScrollController,
                thumbVisibility: true,
                trackVisibility: true,
                thickness: 4.0,
                radius: const Radius.circular(AppRadius.medium),
                child: SingleChildScrollView(
                  controller: clipartScrollController,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      EmojiPickerGrid(
                        onSelected: (name) {
                          final sel = controller.selection;
                          final text = controller.text;
                          final pos = sel.isValid ? sel.baseOffset : text.length;
                          final insert = '{$name}';
                          controller.text = '${text.substring(0, pos)}$insert${text.substring(pos)}';
                          controller.selection = TextSelection.fromPosition(
                            TextPosition(offset: pos + insert.length),
                          );
                          onTextSizeChanged();
                        },
                      ),
                      Divider(height: 1, color: colorBorder),
                      VectorGridView(controller: null, nested: true),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        TextSizeSelector(
          provider: context.read<TextSizeProvider>(),
          onChanged: onTextSizeChanged,
        ),
      ],
    );
  }
}
