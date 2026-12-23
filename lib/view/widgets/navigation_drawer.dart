import 'package:badgemagic/constants.dart';
import 'package:badgemagic/others/localization_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get_it/get_it.dart';

class BMDrawer extends StatefulWidget {
  final int selectedIndex;

  const BMDrawer({super.key, required this.selectedIndex});

  @override
  State<BMDrawer> createState() => _BMDrawerState();
}

class _BMDrawerState extends State<BMDrawer> {
  late int currentIndex;

  @override
  void initState() {
    super.initState();
    currentIndex = widget.selectedIndex;
  }

  void updateSelectedIndex(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = GetIt.instance.get<LocalizationService>().l10n;
    return Drawer(
      backgroundColor: const Color(0xFA0E141E),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: DrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A1628),
                    Color(0xFF04070C),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(color: colorGlassBorder),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        colors: [colorPrimary, colorPurple, colorPink],
                      ).createShader(bounds),
                      child: Text(
                        l10n.appTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'LED Badge Designer',
                      style: TextStyle(
                        color: colorTextMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _buildListTile(
            index: 0,
            icon: Icons.edit,
            title: l10n.createBadges,
            routeName: '/',
          ),
          Semantics(
            label: 'Saved Badges',
            child: _buildListTile(
              index: 1,
              assetIcon: "assets/icons/r_save.png",
              title: l10n.savedBadges,
              routeName: '/savedBadge',
            ),
          ),
          _buildListTile(
            index: 2,
            assetIcon: "assets/icons/r_save.png",
            title: l10n.savedCliparts,
            routeName: '/savedClipart',
          ),
          _buildListTile(
            index: 3,
            assetIcon: "assets/icons/setting.png",
            title: l10n.settings,
            routeName: '/settings',
          ),
        ],
      ),
    );
  }

  Widget _buildListTile({
    required int index,
    IconData? icon,
    String? assetIcon,
    required dynamic title,
    required String routeName,
  }) {
    final isSelected = currentIndex == index;
    return ListTile(
      dense: true,
      leading: icon != null
          ? Icon(
              icon,
              color: isSelected ? colorPrimary : colorTextMuted,
            )
          : Image.asset(
              assetIcon!,
              height: 18,
              color: isSelected ? colorPrimary : colorTextMuted,
            ),
      title: title is String
          ? Text(
              title,
              style: TextStyle(
                color: isSelected ? colorPrimary : colorOnSurface,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            )
          : title,
      selected: isSelected,
      selectedTileColor: colorPrimary.withAlpha(15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      onTap: () {
        updateSelectedIndex(index);
        Navigator.pop(context);
        if (ModalRoute.of(context)?.settings.name == routeName) {
          return;
        }
        Navigator.pushNamedAndRemoveUntil(
          context,
          routeName,
          (route) => route.isFirst,
        );
      },
    );
  }
}
