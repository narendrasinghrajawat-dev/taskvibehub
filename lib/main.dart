import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:task_vibe_hub/core/config/remote_config_service.dart';
import 'package:task_vibe_hub/core/di/injection_container.dart';
import 'package:task_vibe_hub/core/telemetry/performance_service.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:task_vibe_hub/features/auth/presentation/screens/login_screen.dart';
import 'package:task_vibe_hub/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:task_vibe_hub/features/notifications/data/fcm_service.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_vibe_hub/features/tasks/presentation/screens/task_board_screen.dart';
import 'package:task_vibe_hub/firebase_options.dart';



@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('FCM background message: ${message.messageId}');
}



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  await initDependencies();
  await sl<PerformanceService>().init();
  await sl<RemoteConfigService>().init();
  await GetIt.instance<FcmService>().init();
  runApp(const TaskVibeHubApp());
}

class TaskVibeHubApp extends StatelessWidget {
  const TaskVibeHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskVibeHub',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final authService = sl<AuthService>();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return BlocProvider<AuthCubit>(
            create: (_) => sl<AuthCubit>(),
            child: const LoginScreen(),
          );
        }

        final isPasswordUser =
        user.providerData.any((p) => p.providerId == 'password');
        if (isPasswordUser && !user.emailVerified) {
          return BlocProvider<AuthCubit>(
            create: (_) => sl<AuthCubit>(),
            child: VerifyEmailScreen(email: user.email ?? ''),
          );
        }

        return BlocProvider<TaskCubit>(
          create: (_) => sl<TaskCubit>()..watchTasks(user.uid),
          child: TaskBoardScreen(userId: user.uid),
        );
      },
    );
  }
}