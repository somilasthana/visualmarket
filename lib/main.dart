import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';
import 'screens/splash_screen.dart';
import 'services/session_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const VisualMarketApp());
}

class VisualMarketApp extends StatelessWidget {
  const VisualMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VisualMarket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const AppGate(),
    );
  }
}

enum _GateStage { loading, login, splash, home }

class AppGate extends StatefulWidget {
  const AppGate({super.key});

  @override
  State<AppGate> createState() => _AppGateState();
}

class _AppGateState extends State<AppGate> {
  final _sessionStore = SessionStore();
  _GateStage _stage = _GateStage.loading;
  String? _email;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final email = await _sessionStore.readEmail();
    if (!mounted) {
      return;
    }
    setState(() {
      _email = email;
      _stage = email == null ? _GateStage.login : _GateStage.splash;
    });
  }

  Future<void> _handleLogin(String email) async {
    await _sessionStore.saveEmail(email);
    if (!mounted) {
      return;
    }
    setState(() {
      _email = email;
      _stage = _GateStage.splash;
    });
  }

  Future<void> _handleLogout() async {
    await _sessionStore.clear();
    if (!mounted) {
      return;
    }
    setState(() {
      _email = null;
      _stage = _GateStage.login;
    });
  }

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case _GateStage.loading:
        return const Scaffold(
          backgroundColor: AppColors.navy,
          body: SizedBox.expand(),
        );
      case _GateStage.login:
        return LoginScreen(onLoggedIn: _handleLogin);
      case _GateStage.splash:
        return SplashScreen(
          onFinished: () {
            if (!mounted) {
              return;
            }
            setState(() => _stage = _GateStage.home);
          },
        );
      case _GateStage.home:
        return MainShell(
          userEmail: _email ?? '',
          onLogout: _handleLogout,
        );
    }
  }
}
