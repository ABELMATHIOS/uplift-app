import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

enum TutorMethod {
  online('Online', AppTokens.primaryContainer, AppTokens.onPrimaryContainer),
  inPerson(
    'In person',
    AppTokens.neutralContainer,
    AppTokens.onNeutralContainer,
  );

  const TutorMethod(this.label, this.background, this.foreground);

  final String label;
  final Color background;
  final Color foreground;
}

/// Shows a tutor's summary in a search or favorites list.
/// Usage: TutorCard(avatar: avatar, name: 'Abel T.', subtitle: 'Math · Grade 10', priceText: 'ETB 300/hr')
class TutorCard extends StatelessWidget {
  const TutorCard({
    super.key,
    required this.avatar,
    required this.name,
    required this.subtitle,
    required this.priceText,
    this.ratingAvg,
    this.ratingCount = 0,
    this.methods = const [],
    this.verified = true,
    this.topRated = false,
    this.onTap,
  });

  final Widget avatar;
  final String name;
  final String subtitle;
  final String priceText;
  final double? ratingAvg;
  final int ratingCount;
  final List<TutorMethod> methods;
  final bool verified;
  final bool topRated;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avg = ratingAvg;
    final hasRating = avg != null && ratingCount > 0;
    final ratingLine = hasRating
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star, size: 16, color: AppTokens.accent),
              const SizedBox(width: 4),
              Text(
                '${avg.toStringAsFixed(1)} ($ratingCount)',
                style: theme.textTheme.bodySmall,
              ),
            ],
          )
        : Text('New tutor', style: theme.textTheme.bodySmall);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTokens.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    ratingLine,
                    const SizedBox(height: 6),
                    _Pill(
                      text: priceText,
                      background: AppTokens.accentContainer,
                      foreground: AppTokens.onAccentContainer,
                    ),
                    if (methods.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final method in methods)
                            _Pill(
                              text: method.label,
                              background: method.background,
                              foreground: method.foreground,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (verified || topRated) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (verified)
                      const _Pill(
                        text: 'Verified',
                        icon: Icons.check,
                        background: AppTokens.successContainer,
                        foreground: AppTokens.onSuccessContainer,
                      ),
                    if (verified && topRated) const SizedBox(height: 6),
                    if (topRated)
                      const _Pill(
                        text: 'Top rated',
                        background: AppTokens.accent,
                        foreground: AppTokens.onAccent,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String text;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
