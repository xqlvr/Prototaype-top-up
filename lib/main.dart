import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin.dart';
import 'data.dart';
import 'screens.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();
  catalogJson = await rootBundle.loadString('assets/catalog.json');
  runApp(const ProviderScope(child: NerofyApp()));
}

String _id(GoRouterState s) => s.pathParameters['id']!;

final _router = GoRouter(routes: [
  GoRoute(path: '/', builder: (c, s) => const SplashPage()),
  GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingPage()),
  GoRoute(path: '/login', builder: (c, s) => const LoginPage()),
  GoRoute(path: '/register', builder: (c, s) => const RegisterPage()),
  GoRoute(path: '/home', builder: (c, s) => const HomeShell()),
  GoRoute(path: '/search', builder: (c, s) => const SearchPage()),
  GoRoute(path: '/game/:id', builder: (c, s) => GameDetailPage(_id(s))),
  GoRoute(path: '/game/:id/products', builder: (c, s) => ProductsPage(_id(s))),
  GoRoute(path: '/game/:id/account', builder: (c, s) => AccountPage(_id(s), s.uri.queryParameters['p'] ?? '')),
  GoRoute(path: '/checkout/:id', builder: (c, s) => CheckoutPage(_id(s))),
  GoRoute(path: '/method/:id', builder: (c, s) => MethodPage(_id(s))),
  GoRoute(path: '/pay/:id/:m', builder: (c, s) => PayPage(_id(s), s.pathParameters['m']!)),
  GoRoute(path: '/success/:id', builder: (c, s) => SuccessPage(_id(s))),
  GoRoute(path: '/processing/:id', builder: (c, s) => ProcessingPage(_id(s))),
  GoRoute(path: '/order/:id', builder: (c, s) => OrderDetailPage(_id(s))),
  GoRoute(path: '/notifications', builder: (c, s) => const NotificationsPage()),
  GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
  GoRoute(path: '/help', builder: (c, s) => const HelpPage()),
  GoRoute(path: '/about', builder: (c, s) => const AboutPage()),
  GoRoute(path: '/admin', builder: (c, s) => const AdminPage()),
]);

class NerofyApp extends StatelessWidget {
  const NerofyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'Nerofy',
        debugShowCheckedModeBanner: false,
        routerConfig: _router,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: kAccent).copyWith(primary: kAccent, surface: kBg),
          scaffoldBackgroundColor: kBg,
          textTheme: Typography.blackMountainView.apply(bodyColor: kText, displayColor: kText),
          pageTransitionsTheme: const PageTransitionsTheme(builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          }),
        ),
      );
}
