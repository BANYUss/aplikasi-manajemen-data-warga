import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/kartu_keluarga_provider.dart';
import 'providers/warga_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'services/auth_service.dart';
import 'services/dashboard_service.dart';
import 'services/kartu_keluarga_service.dart';
import 'services/warga_service.dart';
import 'widgets/state_views.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ManajemenDataWargaApp(prefs: prefs));
}

class ManajemenDataWargaApp extends StatefulWidget {
  const ManajemenDataWargaApp({
    super.key,
    required this.prefs,
  });

  final SharedPreferences prefs;

  @override
  State<ManajemenDataWargaApp> createState() => _ManajemenDataWargaAppState();
}

class _ManajemenDataWargaAppState extends State<ManajemenDataWargaApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  late final ThemeData _lightTheme;
  late final ApiClient _apiClient;
  late final AuthProvider _authProvider;
  late final DashboardProvider _dashboardProvider;
  late final KartuKeluargaProvider _kartuKeluargaProvider;
  late final WargaProvider _wargaProvider;

  @override
  void initState() {
    super.initState();
    _lightTheme = AppTheme.lightTheme;
    _apiClient = ApiClient(prefs: widget.prefs);
    _authProvider = AuthProvider(
      authService: AuthService(_apiClient),
      apiClient: _apiClient,
      prefs: widget.prefs,
    );
    _dashboardProvider = DashboardProvider(DashboardService(_apiClient));
    _kartuKeluargaProvider =
        KartuKeluargaProvider(KartuKeluargaService(_apiClient));
    _wargaProvider = WargaProvider(WargaService(_apiClient));

    _apiClient.setUnauthorizedHandler(_handleUnauthorized);
    _authProvider.initialize();
  }

  void _handleUnauthorized() {
    _authProvider.handleSessionExpired();
    _dashboardProvider.reset();
    _kartuKeluargaProvider.reset();
    _wargaProvider.reset();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = _navigatorKey.currentState;
      if (navigator != null && navigator.canPop()) {
        navigator.popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  void dispose() {
    _authProvider.dispose();
    _dashboardProvider.dispose();
    _kartuKeluargaProvider.dispose();
    _wargaProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<DashboardProvider>.value(
          value: _dashboardProvider,
        ),
        ChangeNotifierProvider<KartuKeluargaProvider>.value(
          value: _kartuKeluargaProvider,
        ),
        ChangeNotifierProvider<WargaProvider>.value(
          value: _wargaProvider,
        ),
      ],
      child: MaterialApp(
        navigatorKey: _navigatorKey,
        scaffoldMessengerKey: _scaffoldMessengerKey,
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: _lightTheme,
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((p) => p.status);

    switch (status) {
      case AuthStatus.initializing:
        return const Scaffold(
          body: AppLoadingView(message: 'Memeriksa sesi pengguna...'),
        );
      case AuthStatus.authenticated:
        return const MainNavigationScreen();
      case AuthStatus.unauthenticated:
        return const LoginScreen();
    }
  }
}
