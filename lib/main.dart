import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:LuminaLense/screens/home_screen.dart';
import 'package:LuminaLense/screens/live_translation_screen.dart';
import 'package:LuminaLense/screens/login_screen.dart';
import 'package:LuminaLense/screens/pairing_screen.dart';
import 'package:LuminaLense/screens/settings_screen.dart';
import 'package:LuminaLense/screens/signup_screen.dart';
import 'package:LuminaLense/services/supabase_service.dart';
import 'package:LuminaLense/viewmodels/auth_viewmodel.dart';
import 'package:LuminaLense/viewmodels/extract_viewmodel.dart';
import 'package:LuminaLense/viewmodels/history_viewmodel.dart';

import 'viewmodels/ble_viewmodel.dart';
import 'viewmodels/translation_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await SupabaseService().initialize();

  runApp(const LuminaLense());
}

class LuminaLense extends StatelessWidget {
  const LuminaLense({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => BleViewModel()),
        ChangeNotifierProvider(create: (_) => TranslationViewModel()),
        ChangeNotifierProvider(create: (_) => HistoryViewModel()),
        ChangeNotifierProvider(create: (_) => ExtractViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/signup': (_) => const SignupScreen(),
          '/home': (_) => const HomeScreen(),
          '/pair': (_) => const PairingScreen(),
          '/live': (_) => const LiveTranslationScreen(),
          '/settings': (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
