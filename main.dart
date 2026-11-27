import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/hub_provider.dart';
import 'screens/main_shell_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  await storageService.init();

  runApp(
    ChangeNotifierProvider<HubProvider>(
      create: (_) => HubProvider(storageService)..initialize(),
      child: const TechNovaHubApp(),
    ),
  );
}

class TechNovaHubApp extends StatelessWidget {
  const TechNovaHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HubProvider>(
      builder: (context, hub, _) {
        final isArabic = hub.isArabic;

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          builder: (context, child) {
            return Directionality(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const MainShellScreen(),
        );
      },
    );
  }
}
