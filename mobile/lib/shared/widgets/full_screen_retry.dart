import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import 'app_button.dart';

/// Shows a friendly full-screen error state with a retry action.
/// Usage: FullScreenRetry(title: "Couldn't load bookings", onRetry: reload)
class FullScreenRetry extends StatelessWidget {
  const FullScreenRetry({
    super.key,
    required this.onRetry,
    this.title = 'Something went wrong',
    this.message = 'Check your connection and try again.',
    this.retryLabel = 'Retry',
    this.isRetrying = false,
  });

  final VoidCallback onRetry;
  final String title;
  final String message;
  final String retryLabel;
  final bool isRetrying;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppTokens.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.priority_high,
                color: AppTokens.onError,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTokens.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 160,
              child: AppButton(
                label: retryLabel,
                icon: Icons.refresh,
                onPressed: onRetry,
                isLoading: isRetrying,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
