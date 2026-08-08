import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/gallery_provider.dart';
import 'screens/explore_detail_screen.dart';
import 'screens/gallery_mode_screen.dart';
import 'screens/home_angular_adapted_screen.dart';
import 'screens/home_grid_screen.dart';
import 'screens/login_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ApertureTVApp());
}

class ApertureTVApp extends StatelessWidget {
  const ApertureTVApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GalleryProvider(),
      child: MaterialApp(
        title: 'Aperture TV PWA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.tvTheme,
        home: const TVMainWrapper(),
      ),
    );
  }
}

class TVMainWrapper extends StatefulWidget {
  const TVMainWrapper({super.key});

  @override
  State<TVMainWrapper> createState() => _TVMainWrapperState();
}

class _TVMainWrapperState extends State<TVMainWrapper> {
  String _currentRoute = '/login';

  void _navigateTo(String route) {
    setState(() {
      _currentRoute = route;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget currentScreen;
    switch (_currentRoute) {
      case '/login':
        currentScreen = LoginScreen(
          onLoginSuccess: () => _navigateTo('/home'),
        );
        break;
      case '/home':
        currentScreen = HomeAngularAdaptedScreen(
          onNavigate: _navigateTo,
        );
        break;
      case '/explore':
        currentScreen = HomeGridScreen(
          onNavigate: _navigateTo,
        );
        break;
      case '/detail':
        currentScreen = ExploreDetailScreen(
          onNavigate: _navigateTo,
        );
        break;
      case '/gallery':
        currentScreen = GalleryModeScreen(
          onExit: () => _navigateTo('/home'),
        );
        break;
      default:
        currentScreen = HomeAngularAdaptedScreen(
          onNavigate: _navigateTo,
        );
    }

    return Scaffold(
      backgroundColor: AppTheme.darkOnyx,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: AppTheme.darkOnyx,
        child: currentScreen,
      ),
    );
  }
}
