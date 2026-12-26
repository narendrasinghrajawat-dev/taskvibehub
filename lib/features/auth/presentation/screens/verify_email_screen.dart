
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_vibe_hub/features/auth/presentation/cubit/auth_cubit.dart';

class VerifyEmailScreen extends StatelessWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Verify Your Email')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'We sent a verification link to:\n$email',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                if (state.isLoading)
                  const CircularProgressIndicator()
                else ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final verified =
                        await context.read<AuthCubit>().checkEmailVerified();
                        if (verified && context.mounted) {
                          // Trigger rebuild via auth state refresh if needed
                          Navigator.of(context).pushReplacementNamed('/');
                        }
                      },
                      child: const Text("I've Verified"),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () =>
                          context.read<AuthCubit>().resendVerification(),
                      child: const Text('Resend Email'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => context.read<AuthCubit>().signOut(),
                    child: const Text('Sign Out'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}