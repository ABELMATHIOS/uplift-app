import 'package:flutter/material.dart';

import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_status.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/booking_summary_card.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/full_screen_retry.dart';
import '../../shared/widgets/skeleton_card.dart';
import '../../shared/widgets/status_badge.dart';
import '../../shared/widgets/tutor_card.dart';

class ComponentGalleryPage extends StatelessWidget {
  const ComponentGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Component gallery')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: 'AppButton',
            children: [
              AppButton(label: 'Primary', onPressed: () {}),
              AppButton(
                label: 'Secondary',
                variant: AppButtonVariant.secondary,
                onPressed: () {},
              ),
              AppButton(label: 'With icon', icon: Icons.add, onPressed: () {}),
              const AppButton(label: 'Disabled', onPressed: null),
              AppButton(label: 'Loading', isLoading: true, onPressed: () {}),
            ],
          ),
          const _Section(
            title: 'AppTextField',
            children: [
              AppTextField(label: 'Email', hintText: 'you@example.com'),
              AppTextField(label: 'Email', errorText: 'Enter a valid email'),
              AppTextField(label: 'Disabled', enabled: false),
            ],
          ),
          _Section(
            title: 'StatusBadge (all statuses)',
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in AppStatus.values) StatusBadge(status),
                ],
              ),
            ],
          ),
          _Section(
            title: 'EmptyState (N-08)',
            children: [
              EmptyState(
                icon: Icons.chat_bubble_outline,
                title: 'No messages yet',
                message: 'Messages with your tutors will appear here.',
                actionLabel: 'Find a tutor',
                onAction: () {},
              ),
              const EmptyState(
                icon: Icons.notifications_none,
                title: 'You are all caught up',
                message: 'New updates will appear here.',
              ),
              const EmptyState(
                icon: Icons.inbox,
                title: 'No requests right now',
                message: 'New lesson requests will show up here.',
              ),
              const EmptyState(
                icon: Icons.calendar_today,
                title: 'No lessons yet',
                message: 'Confirmed lessons will appear here.',
              ),
              const EmptyState(
                icon: Icons.payments,
                title: 'No earnings yet',
                message: 'Completed lessons will appear here.',
              ),
            ],
          ),
          _Section(
            title: 'TutorCard',
            children: [
              TutorCard(
                avatar: const CircleAvatar(radius: 28, child: Text('AT')),
                name: 'Abel T.',
                subtitle: 'Math · Grade 10',
                ratingAvg: 4.8,
                ratingCount: 12,
                priceText: 'ETB 300/hr',
                methods: const [TutorMethod.online, TutorMethod.inPerson],
                topRated: true,
                onTap: () {},
              ),
              TutorCard(
                avatar: const CircleAvatar(radius: 28, child: Text('DB')),
                name: 'Daniel Bekele with a very long name to test wrapping',
                subtitle:
                    'Mathematics, Physics, Chemistry and many more subjects',
                priceText: 'ETB 250/hr',
                methods: const [TutorMethod.inPerson],
                onTap: () {},
              ),
            ],
          ),
          _Section(
            title: 'BookingSummaryCard (several statuses)',
            children: [
              BookingSummaryCard(
                avatar: const CircleAvatar(radius: 24, child: Text('AT')),
                personName: 'Abel T.',
                subtitle: 'Math · Grade 10',
                whenText: '12 Nov 2026 · 4:00 PM',
                detailText: '60 minutes · Online',
                status: AppStatus.confirmed,
                onTap: () {},
              ),
              const BookingSummaryCard(
                avatar: CircleAvatar(radius: 24, child: Text('SW')),
                personName: 'Selam W.',
                subtitle: 'Physics · University',
                whenText: '14 Nov 2026 · 10:00 AM',
                detailText: '60 minutes · In person',
                status: AppStatus.requested,
              ),
              const BookingSummaryCard(
                avatar: CircleAvatar(radius: 24, child: Text('DK')),
                personName: 'Dawit K.',
                subtitle: 'English · Grade 8',
                whenText: '16 Nov 2026 · 2:00 PM',
                detailText: '60 minutes · Online',
                status: AppStatus.accepted,
              ),
              const BookingSummaryCard(
                avatar: CircleAvatar(radius: 24, child: Text('MT')),
                personName: 'Meron T.',
                subtitle: 'Physics · Grade 11',
                whenText: '18 Nov 2026 · 5:00 PM',
                detailText: '120 minutes · Online',
                status: AppStatus.cancelledByTutor,
              ),
            ],
          ),
          _Section(
            title: 'FullScreenRetry',
            children: [
              FullScreenRetry(title: "Couldn't load bookings", onRetry: () {}),
              FullScreenRetry(onRetry: () {}, isRetrying: true),
            ],
          ),
          const _Section(
            title: 'SkeletonList',
            children: [SkeletonList(count: 3)],
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final child in children) ...[child, const SizedBox(height: 12)],
        ],
      ),
    );
  }
}
