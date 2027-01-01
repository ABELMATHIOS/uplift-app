import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

enum AppButtonVariant { primary, secondary }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = isLoading ? null : onPressed;

    final content = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: variant == AppButtonVariant.primary
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.primary,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final shape = WidgetStatePropertyAll<OutlinedBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
    const size = WidgetStatePropertyAll<Size>(Size.fromHeight(48));

    final filledStyle = ButtonStyle(minimumSize: size, shape: shape);
    final outlinedStyle = ButtonStyle(
      minimumSize: size,
      shape: shape,
      side: const WidgetStatePropertyAll(BorderSide(color: AppTokens.primary)),
    );

    return SizedBox(
      width: double.infinity,
      child: variant == AppButtonVariant.primary
          ? FilledButton(
              onPressed: effectiveOnPressed,
              style: filledStyle,
              child: content,
            )
          : OutlinedButton(
              onPressed: effectiveOnPressed,
              style: outlinedStyle,
              child: content,
            ),
    );
  }
}
