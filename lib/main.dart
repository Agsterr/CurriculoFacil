import 'core/l10n/locale_provider.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/routes/app_router.dart';
import 'core/services/ads/ad_service.dart';
import 'core/services/premium/premium_service.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/storage_provider.dart';
import 'core/services/monetization_service.dart';

Future<void> main() async {
  // ZoneGuard for error catching
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Security: Load Env
    // Opcional: sem o arquivo (ou se ele falhar) o app abre do mesmo jeito; nada depende dele.
    try {
      await dotenv.load(fileName: ".env");
    } catch (e) {
      debugPrint("Sem .env: $e");
      dotenv.testLoad(fileInput: "");
    }
    
    // Initialize Local DB for Desktop
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // Anúncios (consentimento + SDK) sem travar a abertura do app
    unawaited(AdsService.start());

    // Initialize SharedPreferences
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
    ]);
    // Já deixa o anúncio do download carregando em segundo plano.
    // Inicia a loja (compra única) e, se ainda não comprou, o anúncio.
    if (!container.read(premiumProvider).isPremium) {
      unawaited(container.read(adServiceProvider).preload());
    }

    runApp(
      UncontrolledProviderScope(
        container: container,
        child: const CurriculoFacilApp(),
      ),
    );
  }, (error, stack) {
    // TODO: Send to Crashlytics
    debugPrint('Uncaught error: $error');
  });
}

class CurriculoFacilApp extends ConsumerWidget {
  const CurriculoFacilApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final lang = ref.watch(effectiveLangProvider);

    return MaterialApp.router(
      title: 'Currículo Fácil',
      locale: lang.locale,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en'),
        Locale('es'),
      ],
    );
  }
}
