import 'package:flutter/material.dart';

import '../../shared/widgets/app_button.dart';
import '../../shared/widgets/app_status.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/status_badge.dart';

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
            title: 'EmptyState',
            children: [
              const EmptyState(
                icon: Icons.chat_bubble_outline,
                title: 'No messages yet',
                message: 'When you book a tutor, your conversation will appear here.',
              ),
              EmptyState(
                icon: Icons.event_busy,
                title: 'No lessons yet',
                message: 'Find a tutor and request your first lesson.',
                actionLabel: 'Find a tutor',
                onAction: () {},
              ),
            ],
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
