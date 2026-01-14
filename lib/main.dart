import 'dart:io';

import 'package:domus/provider/getit.dart';
import 'package:domus/routes/routes.dart';
import 'package:domus/service/navigation_service.dart';
import 'package:domus/src/features/home_screen/data/models/house_model.dart';
import 'package:domus/src/features/home_screen/home_screen.dart';
import 'package:domus/src/features/home_screen/presentation/component/select_house_screen.dart';
import 'package:domus/src/features/login_screen/login_screen.dart';
// import 'package:domus/src/features/about_screen/about_us_screen.dart';
import 'package:domus/src/features/splash_screen/splash_screen.dart';
import 'package:domus/src/features/user/presentation/cubit/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:permission_handler/permission_handler.dart';

import 'di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  setupLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  final ThemeMode themeMode = ThemeMode.system;
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
          BlocProvider<UserCubit>(create: (_) => sl<UserCubit>()),
        ],
        child: MaterialApp(
      title: 'Domus',
      navigatorKey: getIt<NavigationService>().navigatorKey,
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        fontFamily: 'Nato Sans',
        textSelectionTheme: const TextSelectionThemeData(
          // Set Up for TextFields
          cursorColor: Colors.grey,
          selectionColor: Colors.blueGrey,
        ),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFFF2F2F2),
          //secondary: Color(0xFFF4AE47),
          surface: Color(0xFFC4C4C4),
          background: Color(0xFFFFFFFF),
          error: Color(0xFFB00020),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.black,
          onBackground: Colors.black,
          onError: Colors.white,
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          displayLarge: TextStyle(
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.bold,
            fontSize: 32,
            color: Color(0xFF464646),
          ),
          headlineMedium: TextStyle(
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF464646),
          ),
          headlineSmall: TextStyle(
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w400,
            fontSize: 18,
            color: Color(0xFF464646),
          ),
          titleMedium: TextStyle(
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w400,
            fontSize: 18,
            color: Color(0xFFBDBDBD),
          ),
          bodySmall: TextStyle(
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w400,
            fontSize: 12,
            color: Color(0xFFBDBDBD),
          ),
          bodyMedium: TextStyle(
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: Color(0xFF464646),
          ),
        ),
      ),
      routes: routes,
      home: const AppStart(),
    )
    );
  }
}
class AppStart extends StatefulWidget {
  const AppStart({super.key});

  @override
  State<AppStart> createState() => _AppStartState();
}

class _AppStartState extends State<AppStart> {
  bool? _hasToken;
  bool _permReady = false;


  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _requestStartupPermissions();
    if (!mounted) return;
    setState(() => _permReady = true);

    await _bootstrap(); // phần bạn đang có (check token + loadMe)
  }
  Future<void> _requestStartupPermissions() async {
    final perms = <Permission>[
      Permission.location,
      if (Platform.isAndroid) Permission.nearbyWifiDevices,
    ];

    final statuses = await perms.request();

    final permanentlyDenied = statuses.entries.any((e) =>
    e.value.isPermanentlyDenied || e.value.isRestricted);

    if (permanentlyDenied && mounted) {
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Cần cấp quyền'),
          content: const Text(
            'Cấp quyền Vị trí / Wi-Fi để ứng dụng hoạt động đầy đủ.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Để sau')),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await openAppSettings();
              },
              child: const Text('Mở cài đặt'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _bootstrap() async {
    const storage = FlutterSecureStorage();
    final token = await storage.read(key: 'access_token');
    final ok = token != null && token.isNotEmpty;
    if (!ok) {
      await storage.delete(key: 'selected_house');
    }

    if (!mounted) return;
    setState(() => _hasToken = ok);

    if (ok) {
      // có token thì load user trước
      await context.read<UserCubit>().loadMe();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_permReady) return const SplashScreen();


    // đang kiểm tra token
    if (_hasToken == null) return const SplashScreen();

    // không có token -> tuỳ flow của bạn (Splash/Login)
    if (_hasToken == false) return const SplashScreen(); // hoặc LoginScreen()

    // có token -> chờ UserCubit
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        bool hasHouse(HouseModel? h) => h != null && h.id.trim().isNotEmpty;

        return state.when(
          initial: () => const SplashScreen(),
          loading: (cached) {
            if (!hasHouse(cached?.selectedHouse)) return const SelectHouseScreen();
            return const HomeScreen();
          },
          failure: (msg, cached) {
            // tuỳ bạn: show lỗi / đẩy về Login
            return const LoginScreen();
          },
          loaded: (user) {
            if (!hasHouse(user.selectedHouse)) return const SelectHouseScreen();
            return const HomeScreen();
          },
        );
      },
    );
  }
}



///---------------Build Release Apk----------------///
///flutter build apk --build-name=1.0.x --build-number=x
