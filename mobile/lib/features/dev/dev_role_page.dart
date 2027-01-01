import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_button.dart';

/// Development-only start page. Real login arrives with UP-06,
/// which will replace this page with the sign-in screen.
class DevRolePage extends StatelessWidget {
  const DevRolePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a role')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Development only. Real login comes with UP-06.'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.pushNamed('student-home'),
                child: const Text('Student'),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => context.pushNamed('tutor-home'),
                child: const Text('Tutor'),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Component gallery',
                variant: AppButtonVariant.secondary,
                onPressed: () => context.push('/dev/gallery'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
