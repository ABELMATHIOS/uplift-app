import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';
import 'app_status.dart';
import 'status_badge.dart';

/// Shows a booking's summary in a student or tutor booking list.
/// Usage: BookingSummaryCard(avatar: avatar, personName: 'Abel T.', subtitle: 'Math · Grade 10', whenText: '12 Nov · 4:00 PM', detailText: '60 minutes · Online', status: AppStatus.confirmed)
class BookingSummaryCard extends StatelessWidget {
  const BookingSummaryCard({
    super.key,
    required this.avatar,
    required this.personName,
    required this.subtitle,
    required this.whenText,
    required this.detailText,
    required this.status,
    this.onTap,
  });

  final Widget avatar;
  final String personName;
  final String subtitle;
  final String whenText;
  final String detailText;
  final AppStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  avatar,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          personName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppTokens.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                whenText,
                style: theme.textTheme.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      detailText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTokens.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
