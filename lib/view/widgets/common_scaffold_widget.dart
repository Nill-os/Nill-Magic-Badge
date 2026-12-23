import 'package:badgemagic/constants.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:badgemagic/providers/animation_badge_provider.dart';
import 'package:badgemagic/theme/glass.dart';
import 'package:badgemagic/view/widgets/navigation_drawer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

class CommonScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Key? scaffoldKey;
  final int index;
  final List<Widget>? actions;
  final Widget? bottomNavigationBar;
  final bool resizeToAvoidBottomInset;

  const CommonScaffold({
    super.key,
    required this.body,
    required this.title,
    this.scaffoldKey,
    this.actions,
    required this.index,
    this.bottomNavigationBar,
    this.resizeToAvoidBottomInset = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = GetIt.instance.get<LocalizationService>().l10n;
    return Scaffold(
      key: scaffoldKey,
      backgroundColor: colorTransparent,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        leading: Builder(builder: (context) {
          return IconButton(
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
            icon: const Icon(Icons.menu, color: colorOnSurface),
          );
        }),
        backgroundColor: colorGlass,
        surfaceTintColor: colorTransparent,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(
            color: colorPrimary,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [colorPrimary, colorPurple, colorPink],
              ),
            ),
          ),
        ),
        actions: [
          Selector<AnimationBadgeProvider, bool>(
            selector: (_, p) => p.isNgConnected,
            builder: (context, isConnected, _) {
              if (!isConnected) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorSuccess.withAlpha(25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: colorSuccess.withAlpha(100), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          color: colorSuccess,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: colorSuccess.withAlpha(120), blurRadius: 6),
                          ],
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        l10n.connected,
                        style: TextStyle(
                          color: colorSuccess,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (actions != null) ...actions!,
        ],
      ),
      drawer: BMDrawer(selectedIndex: index),
      body: AuroraBackground(child: body),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
