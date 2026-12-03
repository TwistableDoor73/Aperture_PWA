import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/api_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/activity_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/feed_provider.dart';
import 'providers/message_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/search_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/post_repository.dart';
import 'repositories/user_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/home_shell_screen.dart';
import 'screens/splash_screen.dart';
import 'services/api_client.dart';
import 'services/auth_service.dart';
import 'services/ble_service.dart';
import 'services/message_service.dart';
import 'services/post_service.dart';
import 'services/user_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ApertureApp());
}

class ApertureApp extends StatefulWidget {
  const ApertureApp({super.key});

  @override
  State<ApertureApp> createState() => _ApertureAppState();
}

class _ApertureAppState extends State<ApertureApp> {
  late final ApiClient _apiClient;
  late final AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();

    _apiClient = ApiClient(
      baseUrl: ApiConfig.apiBaseUrl,
      tokenProvider: () async {
        final prefs = await SharedPreferences.getInstance();
        return prefs.getString('auth_token');
      },
    );

    final authRepository = AuthRepository(AuthService(_apiClient));
    final userRepository = UserRepository(UserService(_apiClient));
    _authProvider = AuthProvider(authRepository, userRepository);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _authProvider.init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<FeedProvider>(
          create: (context) =>
              FeedProvider(PostRepository(PostService(_apiClient))),
        ),
        ChangeNotifierProvider<ProfileProvider>(
          create: (context) => ProfileProvider(
            UserRepository(UserService(_apiClient)),
            PostRepository(PostService(_apiClient)),
          ),
        ),
        ChangeNotifierProvider<SearchProvider>(
          create: (context) =>
              SearchProvider(UserRepository(UserService(_apiClient))),
        ),
        Provider<MessageService>(create: (_) => MessageService(_apiClient)),
        ChangeNotifierProvider<MessageProvider>(
          create: (context) => MessageProvider(context.read<MessageService>()),
        ),
        ChangeNotifierProvider<ActivityProvider>(
          create: (context) => ActivityProvider(BleService()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Aperture Mobile',
        theme: AppTheme.dark(),
        home: Consumer<AuthProvider>(
          builder: (context, auth, child) {
            if (auth.status == AuthStatus.unknown ||
                auth.status == AuthStatus.loading) {
              return const SplashScreen();
            }
            if (!auth.isAuthenticated) {
              return const LoginScreen();
            }
            return const HomeShellScreen();
          },
        ),
      ),
    );
  }
}
