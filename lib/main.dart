import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_theme.dart';
import 'services/notification_service.dart';
import 'background/background_worker.dart';
import 'screens/splash_screen.dart';

// Supabase credentials

Future<void> main() async {
  await dotenv.load(fileName: ".env");
  final supabaseUrl = dotenv.get("FLUTTER_SUPABASE_URL");
  final anonKey = dotenv.get("FLUTTER_SUPABASE_ANON_KEY");
  print(supabaseUrl);
  print(anonKey);
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('App starting...😀');

  try {
    await Supabase.initialize(url: supabaseUrl, anonKey: anonKey);
    debugPrint('Supabase initialized');
  } catch (e) {
    debugPrint('Supabase init error: $e');
  }

  try {
    await NotificationService.initialize();
    debugPrint('Notifications initialized');
  } catch (e) {
    debugPrint('Notifications init error: $e');
  }

  _initSecondaryServices();

  runApp(const ProviderScope(child: SilentSyncApp()));
}

Future<void> _initSecondaryServices() async {
  try {
    await registerBackgroundWorker();
    debugPrint('Background worker registered');
  } catch (e) {
    debugPrint('Secondary init error: $e');
  }
}

class SilentSyncApp extends StatelessWidget {
  const SilentSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Silent Sync',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: const SplashScreen(),
    );
  }
}
