import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/core/di/injection_container.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:task_vibe_hub/features/auth/presentation/screens/login_screen.dart';
import 'package:task_vibe_hub/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_cubit.dart';
import 'package:task_vibe_hub/features/tasks/presentation/screens/task_board_screen.dart';
import 'package:task_vibe_hub/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initDependencies();
  runApp(const TaskVibeHubApp());
}

class TaskVibeHubApp extends StatelessWidget {
  const TaskVibeHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskVibeHub',
      debugShowCheckedModeBanner: false,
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

        final isPasswordUser = user.providerData.any((p) => p.providerId == 'password');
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