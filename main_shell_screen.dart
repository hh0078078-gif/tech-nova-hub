import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/localization/app_strings.dart';
import '../providers/hub_provider.dart';
import 'dashboard_screen.dart';
import 'project_editor_screen.dart';
import 'projects_screen.dart';
import 'settings_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _openTab(int index) {
    setState(() => _currentIndex = index);
  }

  Future<void> _openNewProjectEditor() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ProjectEditorScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        if (hub.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.bgVoid,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.purpleBright),
            ),
          );
        }

        final strings = AppStrings(hub.langCode);
        final isDesktop =
            MediaQuery.of(context).size.width >= AppConstants.desktopBreakpoint;

        final screens = [
          DashboardScreen(
            onNavigateTab: _openTab,
            onAddProject: _openNewProjectEditor,
          ),
          ProjectsScreen(onAddProject: _openNewProjectEditor),
          const SettingsScreen(),
        ];

        final navItems = [
          _NavItem(
            icon: Icons.dashboard_rounded,
            label: strings.tr('dashboard'),
          ),
          _NavItem(
            icon: Icons.folder_copy_rounded,
            label: strings.tr('projects'),
          ),
          _NavItem(
            icon: Icons.settings_rounded,
            label: strings.tr('settings'),
          ),
        ];

        return Scaffold(
          backgroundColor: AppColors.bgVoid,
          body: Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.75, -0.75),
                radius: 1.3,
                colors: [
                  Color(0x288B5CF6),
                  AppColors.bgPrimary,
                  AppColors.bgVoid,
                ],
              ),
            ),
            child: Row(
              children: [
                if (isDesktop) _buildDesktopRail(hub, strings, navItems),
                Expanded(
                  child: IndexedStack(
                    index: _currentIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: isDesktop
              ? null
              : NavigationBar(
                  selectedIndex: _currentIndex,
                  backgroundColor: AppColors.bgElevated.withOpacity(0.96),
                  indicatorColor: AppColors.purplePrimary.withOpacity(0.25),
                  onDestinationSelected: _openTab,
                  destinations: navItems
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.icon, color: AppColors.textSecondary),
                          selectedIcon: Icon(
                            item.icon,
                            color: AppColors.purpleBright,
                          ),
                          label: item.label,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    );
  }

  Widget _buildDesktopRail(
    HubProvider hub,
    AppStrings strings,
    List<_NavItem> navItems,
  ) {
    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: AppColors.bgElevated.withOpacity(0.78),
        border: Border(
          left: hub.isArabic
              ? BorderSide(color: AppColors.glassBorder.withOpacity(0.6))
              : BorderSide.none,
          right: !hub.isArabic
              ? BorderSide(color: AppColors.glassBorder.withOpacity(0.6))
              : BorderSide.none,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.purpleBright,
                          AppColors.purpleDeep,
                        ],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.purpleGlow,
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.hub_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          hub.isArabic
                              ? AppConstants.appTaglineAr
                              : AppConstants.appTaglineEn,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 10.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _openNewProjectEditor,
                icon: const Icon(Icons.add_rounded, size: 19),
                label: Text(
                  strings.tr('add_project'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 24),
              ...List.generate(navItems.length, (index) {
                final item = navItems[index];
                final selected = _currentIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: selected
                        ? AppColors.purplePrimary.withOpacity(0.18)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => _openTab(index),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected
                                ? AppColors.purpleBright.withOpacity(0.5)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 20,
                              color: selected
                                  ? AppColors.purpleBright
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontSize: 13.5,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.bgVoid.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.purplePrimary.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shield_moon_rounded,
                      size: 16,
                      color: AppColors.purpleBright,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hub.isArabic
                            ? 'تخزين محلي 100% دون إنترنت'
                            : '100% Local Offline Storage',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  const _NavItem({required this.icon, required this.label});
}
