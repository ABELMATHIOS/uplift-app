import 'package:flutter/material.dart';

import 'app_status.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});

  final AppStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = paletteFor(status.tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: palette.foreground, fontWeight: FontWeight.w600),
      ),
    );
  }
}
