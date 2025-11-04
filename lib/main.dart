import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wearable_devices/app/main_app/initial_screen/presentation/ui/initial_screen.dart';
import 'app/main_app/shared/utils/dependency_injection.dart';
import 'app/main_app/auth_screen/presentation/bloc/auth_bloc.dart';
import 'app/main_app/auth_screen/presentation/bloc/auth_event.dart';
import 'app/main_app/auth_screen/presentation/bloc/auth_state.dart';
import 'app/main_app/auth_screen/presentation/ui/auth_screen.dart';
import 'app/main_app/auth_screen/presentation/ui/register_screen.dart';
import 'app/main_app/home_screen/presentation/ui/home_screen.dart';
import 'app/main_app/device_screen/presentation/ui/device_search_screen.dart';
import 'app/main_app/device_screen/presentation/ui/device_details_screen.dart';
import 'app/main_app/device_screen/presentation/ui/wearable_data_screen.dart';
import 'app/main_app/device_screen/presentation/bloc/device_bloc.dart';
import 'app/main_app/shared/constants/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const WearableDevicesApp());
}

class WearableDevicesApp extends StatelessWidget {
  const WearableDevicesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => getIt<AuthBloc>()..add(CheckAuthStatus()),
        ),
        BlocProvider(
          create: (context) => getIt<DeviceBloc>(),
        ),
      ],
      child: Builder(
        builder: (context) {
          return MaterialApp.router(
            title: 'Wearable Devices Manager',
            locale: const Locale('en'),
            theme: _buildTheme(),
            routerConfig: _createRouter(context),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: AppColors.surfaceLight,
      ),
    );
  }

  GoRouter _createRouter(BuildContext context) {
    return GoRouter(
      initialLocation: '/', // Начинаем с Splash Screen
      redirect: (context, state) {
        final authBloc = BlocProvider.of<AuthBloc>(context);
        final authState = authBloc.state;
        
        final isSplashRoute = state.matchedLocation == '/';
        final isAuthRoute = state.matchedLocation == '/auth';
        final isRegisterRoute = state.matchedLocation == '/register';
        final isAuthenticated = authState is AuthAuthenticated;
        
        // Если это начальная загрузка и мы на splash экране, остаемся там
        if (isSplashRoute) {
          return null; // Позволяем Splash Screen самому решать куда перенаправить
        }
        
        // Если пользователь не аутентифицирован и пытается попасть на защищенные страницы
        if (!isAuthenticated && !isAuthRoute && !isRegisterRoute) {
          return '/auth';
        }
        
        // Если пользователь аутентифицирован и пытается попасть на страницы авторизации
        if (isAuthenticated && (isAuthRoute || isRegisterRoute)) {
          return '/home';
        }
        
        return null;
      },
      refreshListenable: GoRouterRefreshStream(
        BlocProvider.of<AuthBloc>(context).stream,
      ),
      routes: [
        GoRoute(
          path: '/',
          name: 'splash',
          builder: (context, state) => const InitialScreen(),
        ),
        GoRoute(
          path: '/auth',
          name: 'auth',
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/home',
          name: 'home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/device-search',
          name: 'device-search',
          builder: (context, state) => const DeviceSearchScreen(),
        ),
        GoRoute(
          path: '/device-details/:deviceId',
          name: 'device-details',
          builder: (context, state) {
            final deviceId = state.pathParameters['deviceId']!;
            return DeviceDetailsScreen(deviceId: deviceId);
          },
        ),
        GoRoute(
          path: '/wearable-data/:deviceId',
          name: 'wearable-data',
          builder: (context, state) {
            final deviceId = state.pathParameters['deviceId']!;
            return WearableDataScreen(deviceId: deviceId);
          },
        ),
      ],
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<AuthState> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (AuthState state) {
        notifyListeners();
      },
    );
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}