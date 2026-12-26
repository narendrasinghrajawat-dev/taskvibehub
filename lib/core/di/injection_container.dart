
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Feature repositories and cubits will be registered step by step.
  // Example pattern:
  // sl.registerLazySingleton<TaskRepository>(() => TaskRepositoryImpl(...));
  // sl.registerFactory(() => TaskCubit(repository: sl()));
}