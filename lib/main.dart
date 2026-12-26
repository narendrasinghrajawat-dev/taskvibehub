import 'package:flutter/material.dart';
import 'package:task_vibe_hub/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const Scaffold(
        body: Center(
          child: Text('TaskVibeHub — Step 1 Foundation Ready'),
        ),
      ),
    );
  }
}