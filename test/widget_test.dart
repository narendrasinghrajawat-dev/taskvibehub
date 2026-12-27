import 'package:flutter_test/flutter_test.dart';
import 'package:task_vibe_hub/features/auth/presentation/cubit/auth_cubit.dart';

void main() {
  test('AuthState defaults are clean', () {
    const state = AuthState();
    expect(state.isLoading, isFalse);
    expect(state.errorMessage, isNull);
  });
}
