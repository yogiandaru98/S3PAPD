import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/providers.dart';
import 'providers/providers_admin.dart';
import 'providers/providers_ringkasan.dart';
import 'providers/providers_server_permintaan.dart';
import 'providers/theme_provider.dart';
import 'screens/home_shell.dart';
import 'screens/screens.dart';
import 'services/services.dart';
import 'theme/app_theme.dart';
import 'widgets/brand_mark.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = TokenStorage();
  final config = ServerConfigService(prefs);
  final api = ApiService(storage, config);

  runApp(MultiProvider(
    providers: [
      Provider<SharedPreferences>.value(value: prefs),
      Provider<TokenStorage>.value(value: storage),
      Provider<ServerConfigService>.value(value: config),
      Provider<ApiService>.value(value: api),
      ChangeNotifierProvider(create: (_) => ServerProvider(config, api)),
      ChangeNotifierProvider(create: (_) => ThemeProvider(prefs)),
      ChangeNotifierProvider(create: (_) => AuthProvider(api, storage)),
      ChangeNotifierProvider(
        create: (ctx) => PermintaanProvider(
          ctx.read<ApiService>(),
          ctx.read<AuthProvider>(),
        ),
      ),
      ChangeNotifierProvider(
        create: (ctx) => RingkasanProvider(
          ctx.read<ApiService>(),
          ctx.read<AuthProvider>(),
        ),
      ),
      ChangeNotifierProvider(
        create: (ctx) => PilihanProvider(
          ctx.read<ApiService>(),
          ctx.read<AuthProvider>(),
        ),
      ),
      ChangeNotifierProvider(
        create: (ctx) => PenggunaProvider(
          ctx.read<ApiService>(),
          ctx.read<AuthProvider>(),
        ),
      ),
      ChangeNotifierProvider(
        create: (ctx) => PerangkatDaerahProvider(
          ctx.read<ApiService>(),
          ctx.read<AuthProvider>(),
        ),
      ),
    ],
    child: const S3PapdApp(),
  ));
}

class S3PapdApp extends StatelessWidget {
  const S3PapdApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tema = context.watch<ThemeProvider>();
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'S3PAPD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: tema.mode,
      home: const AuthGate(),
    );
  }
}

/// Menentukan layar awal: cek token tersimpan, lalu login atau daftar.
/// Juga menangani 401 di tengah sesi: kembali ke login dengan pesan Sesi berakhir.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<bool> _restore;

  @override
  void initState() {
    super.initState();
    _restore = context.read<AuthProvider>().tryRestoreSession();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return FutureBuilder<bool>(
      future: _restore,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BrandMark(size: 56),
                  SizedBox(height: 20),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                ],
              ),
            ),
          );
        }
        if (auth.sessionExpired && !auth.isAuthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            navigatorKey.currentState?.popUntil((route) => route.isFirst);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Sesi berakhir. Silakan login kembali.'),
              ),
            );
            context.read<AuthProvider>().clearSessionExpiredFlag();
            context.read<PermintaanProvider>().clearError();
          });
          return const LoginScreen();
        }
        if (auth.isAuthenticated) {
          return const HomeShell();
        }
        return const LoginScreen();
      },
    );
  }
}
