import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/supabase_config.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/money_provider.dart';
import 'repositories/auth_repository.dart';
import 'repositories/budget_repository.dart';
import 'repositories/transaction_repository.dart';
import 'screens/auth/login_screen.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SupabaseClient? supabaseClient;
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    supabaseClient = Supabase.instance.client;
  }

  runApp(MoneyMateApp(supabaseClient: supabaseClient));
}

class MoneyMateApp extends StatelessWidget {
  final SupabaseClient? supabaseClient;

  const MoneyMateApp({super.key, this.supabaseClient});

  @override
  Widget build(BuildContext context) {
    final AuthRepository authRepository = supabaseClient != null
        ? SupabaseAuthRepository(supabaseClient!)
        : LocalAuthRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            repository: authRepository,
            isCloudMode: supabaseClient != null,
          )..initialize(),
        ),
        ChangeNotifierProxyProvider<AuthProvider, MoneyProvider>(
          create: (_) => MoneyProvider(
            localTransactionRepo: LocalTransactionRepository(),
            localBudgetRepo: LocalBudgetRepository(),
            cloudTransactionRepo: supabaseClient != null
                ? SupabaseTransactionRepository(supabaseClient!)
                : null,
            cloudBudgetRepo: supabaseClient != null
                ? SupabaseBudgetRepository(supabaseClient!)
                : null,
          )..loadThemePreference(),
          update: (_, auth, money) {
            final provider = money!;
            if (auth.isInitialized) {
              Future.microtask(() => provider.bindUser(auth.user));
            }
            return provider;
          },
        ),
      ],
      child: Consumer<MoneyProvider>(
        builder: (context, money, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'MoneyMate',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: money.themeMode,
            home: const _AuthGate(),
          );
        },
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!auth.isAuthenticated) {
      return const LoginScreen();
    }

    return const MainShell();
  }
}
