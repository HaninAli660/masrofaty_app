import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/di/injection.dart';
import 'core/localization/app_language.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/auth/presentation/pages/verify_email_page.dart';
import 'features/expenses/presentation/cubit/expenses_cubit.dart';
import 'features/expenses/presentation/pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await Hive.initFlutter();
  final settings = await Hive.openBox('settings');
  appLocale.value = Locale(settings.get('locale', defaultValue: 'ar'));
  selectedCurrency.value = settings.get('currency', defaultValue: 'EGP');
  await initDependencies();
  runApp(const MasrofatyApp());
}

class MasrofatyApp extends StatelessWidget {
  const MasrofatyApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale>(
    valueListenable: appLocale,
    builder: (context, locale, _) => MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ExpensesCubit>()..load()),
        BlocProvider(create: (_) => sl<AuthCubit>()..loadCurrentUser()),
      ],
      child: MaterialApp(
        title: 'Masrofaty',
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: AppTheme.light,
        home: const AuthGate(),
      ),
    ),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    builder: (context, state) {
      if (state.loading && state.user == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (state.user == null) return const AuthPage();
      if (!state.user!.isEmailVerified) return const VerifyEmailPage();
      return const HomePage();
    },
  );
}
