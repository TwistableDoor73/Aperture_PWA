import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/api_config.dart';
import '../models/user_profile.dart';
import '../providers/wearable_app_provider.dart';
import '../theme/wear_theme.dart';
import 'wearable_profile_screen.dart';
import 'wearable_qr_screen.dart';
import 'wearable_sensors_screen.dart';

enum _WearableView { profile, qr, sensors }

class WearableHomeScreen extends StatefulWidget {
  const WearableHomeScreen({super.key});

  @override
  State<WearableHomeScreen> createState() => _WearableHomeScreenState();
}

class _WearableHomeScreenState extends State<WearableHomeScreen> {
  _WearableView _activeView = _WearableView.profile;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WearableAppProvider>();
    final fallbackUser = const UserProfile(
      fullName: 'Cargando',
      username: '@...',
      avatarUrl: '',
      followers: 0,
      likes: 0,
      profileUrl: '${ApiConfig.profileBaseUrl}/unknown',
    );

    final user = provider.connectedUser ?? fallbackUser;

    Widget activeScreen;
    switch (_activeView) {
      case _WearableView.profile:
        activeScreen = WearableProfileScreen(
          user: user,
          isLoadingUser: provider.isUserLoading,
          onOpenQr: () => setState(() => _activeView = _WearableView.qr),
          onOpenSensors: () =>
              setState(() => _activeView = _WearableView.sensors),
        );
      case _WearableView.qr:
        activeScreen = WearableQrScreen(
          user: user,
          onBack: () => setState(() => _activeView = _WearableView.profile),
        );
      case _WearableView.sensors:
        activeScreen = WearableSensorsScreen(
          metrics: provider.metrics,
          isSampling: provider.isSampling,
          isBleReady: provider.isBleReady,
          onBack: () => setState(() => _activeView = _WearableView.profile),
          onToggleSampling: provider.toggleSampling,
        );
    }

    return Scaffold(
      backgroundColor: WearTheme.darkBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final side = constraints.biggest.shortestSide;

            return Center(
              child: SizedBox(
                width: side,
                height: side,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: WearTheme.cardSurface,
                        shape: BoxShape.circle,
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 230),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: activeScreen,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
