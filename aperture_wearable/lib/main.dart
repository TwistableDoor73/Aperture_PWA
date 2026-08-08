import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/wearable_app_provider.dart';
import 'screens/wearable_home_screen.dart';
import 'theme/wear_theme.dart';

void main() {
  runApp(const ApertureWearableApp());
}

class ApertureWearableApp extends StatelessWidget {
  const ApertureWearableApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WearableAppProvider(),
      child: MaterialApp(
        title: 'Aperture Wear OS',
        debugShowCheckedModeBanner: false,
        theme: WearTheme.theme,
        home: const WearableHomeScreen(),
      ),
    );
  }
}
