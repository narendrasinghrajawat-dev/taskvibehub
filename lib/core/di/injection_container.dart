import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get_it/get_it.dart';
import 'package:task_vibe_hub/core/notifications/local_notification_service.dart';
import 'package:task_vibe_hub/core/storage/secure_storage_service.dart';
import 'package:task_vibe_hub/core/telemetry/telemetry_service.dart';
import 'package:task_vibe_hub/features/auth/data/auth_service.dart';
import 'package:task_vibe_hub/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:task_vibe_hub/features/notifications/data/fcm_service.dart';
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

  if (!sl.isRegistered<SecureStorageService>()) {
    sl.registerLazySingleton<SecureStorageService>(() => SecureStorageService());
  }

  if (!sl.isRegistered<TelemetryService>()) {
    sl.registerLazySingleton<TelemetryService>(
          () => TelemetryService(
        FirebaseAnalytics.instance,
        FirebaseCrashlytics.instance,
      ),
    );
  }

  if (!sl.isRegistered<LocalNotificationService>()) {
    sl.registerLazySingleton<LocalNotificationService>(
          () => LocalNotificationService(),
    );
  }

  sl.registerFactory<AuthCubit>(
        () => AuthCubit(
      sl<AuthService>(),
      secureStorage: sl<SecureStorageService>(),
      telemetry: sl<TelemetryService>(),
    ),
  );

  sl.registerFactory<TaskCubit>(
        () => TaskCubit(repository: sl<TaskRepository>()),
  );

  sl.registerLazySingleton<FcmService>(
        () => FcmService(
      FirebaseMessaging.instance,
      sl<SecureStorageService>(),
      sl<LocalNotificationService>(),
      telemetry: sl<TelemetryService>(),
    ),
  );

  sl.registerLazySingleton<FcmService>(
        () => FcmService(
      FirebaseMessaging.instance,
      sl<SecureStorageService>(),
      sl<LocalNotificationService>(),
      telemetry: sl<TelemetryService>(),
    ),
  );

  sl.registerFactory<AuthCubit>(
        () => AuthCubit(
      sl<AuthService>(),
      secureStorage: sl<SecureStorageService>(),
      telemetry: sl<TelemetryService>(),
      fcmService: sl<FcmService>(),
    ),
  );

}
