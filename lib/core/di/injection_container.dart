import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get_it/get_it.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:task_vibe_hub/features/tasks/data/task_repository_impl.dart';
import 'package:task_vibe_hub/features/tasks/domain/repositories/task_repository.dart';
import 'package:task_vibe_hub/features/tasks/presentation/cubit/task_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton<FirebaseFirestore>(() => FirebaseFirestore.instance);
  sl.registerLazySingleton<AuthService>(() => AuthService());
  sl.registerLazySingleton<TaskRepository>(
        () => TaskRepositoryImpl(sl<FirebaseFirestore>()),
  );

  sl.registerFactory<AuthCubit>(() => AuthCubit(sl<AuthService>()));
  sl.registerFactory<TaskCubit>(
        () => TaskCubit(repository: sl<TaskRepository>()),
  );
}