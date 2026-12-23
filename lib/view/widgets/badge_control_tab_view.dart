import 'package:badgemagic/view/widgets/home_screen_tabs.dart';
import 'package:badgemagic/view/widgets/settings_tab.dart';
import 'package:badgemagic/view/widgets/transition_tab.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BadgeControlTabView extends StatelessWidget {
  final TabController controller;
  final ValueChanged<String> onGifSelected;
  final String? selectedGifPath;
  final VoidCallback onTextSizeChanged;

  const BadgeControlTabView({
    super.key,
    required this.controller,
    required this.onGifSelected,
    required this.onTextSizeChanged,
    this.selectedGifPath,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      child: TabBarView(
        physics: const NeverScrollableScrollPhysics(),
        controller: controller,
        children: [
          SettingsTab(onTextSizeChanged: onTextSizeChanged),
          const TransitionTab(),
          const EffectTab(),
          AnimationTab(
            onGifSelected: onGifSelected,
            selectedGifPath: selectedGifPath,
          ),
        ],
      ),
    );
  }
}
