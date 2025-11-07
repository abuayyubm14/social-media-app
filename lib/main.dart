import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_media_app/config/app_config.dart';
import 'package:social_media_app/core/di/service_locator.dart';
import 'package:social_media_app/core/error/error_handler.dart';
import 'package:social_media_app/core/l10n/app_localizations.dart';
import 'package:social_media_app/core/l10n/language_cubit.dart';
import 'package:social_media_app/core/services/analytics_service.dart';
import 'package:social_media_app/core/services/crashlytics_service.dart';
import 'package:social_media_app/core/services/notification_service.dart';
import 'package:social_media_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:social_media_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:social_media_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:social_media_app/features/auth/presentation/pages/login_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/splash_screen.dart';
import 'package:social_media_app/features/feed/domain/repositories/post_repository.dart';
import 'package:social_media_app/features/feed/presentation/bloc/feed_bloc.dart';
import 'package:social_media_app/features/feed/presentation/pages/home_page.dart';
import 'package:social_media_app/firebase_options.dart';

Future<void> main() async {
  await initializeApp();

  runApp(const MyApp());
}

Future<void> initializeApp() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Setup service locator
  setupServiceLocator();

  // Register language cubit
  serviceLocator.registerSingleton<LanguageCubit>(LanguageCubit(prefs));
  await serviceLocator.get<LanguageCubit>().loadSavedLanguage();

  // Initialize core services
  await serviceLocator.get<CrashlyticsService>().init();
  await serviceLocator.get<NotificationService>().init();

  // Set up error handling
  FlutterError.onError = (FlutterErrorDetails details) {
    serviceLocator.get<ErrorHandler>().handleError(
      details.exception,
      details.stack,
      context: 'Flutter Error',
      extras: {'library': details.library},
    );
  };
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LanguageCubit>(
          create: (context) => serviceLocator.get<LanguageCubit>(),
        ),
        BlocProvider<AuthBloc>(
          create: (context) =>
              AuthBloc(authRepository: serviceLocator.get<AuthRepository>())
                ..add(CheckAuthStatusEvent()),
        ),
        BlocProvider<FeedBloc>(
          create: (context) =>
              FeedBloc(postRepository: serviceLocator.get<PostRepository>()),
        ),
      ],
      child: BlocBuilder<LanguageCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            navigatorObservers: [
              serviceLocator.get<AnalyticsService>().getAnalyticsObserver(),
            ],
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: Brightness.light,
              ),
              textTheme: GoogleFonts.interTextTheme(),
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
              elevatedButtonTheme: ElevatedButtonThemeData(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ),
            initialRoute: '/',
            routes: {
              '/': (context) => const SplashScreen(),
              '/login': (context) => const LoginPage(),
              '/home': (context) => const HomePage(),
            },
          );
        },
      ),
    );
  }
}
