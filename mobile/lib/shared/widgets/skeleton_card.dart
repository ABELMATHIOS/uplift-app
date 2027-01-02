import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

/// Shows an animated placeholder card while list content is loading.
/// Usage: const SkeletonCard(), or const SkeletonList(count: 4)
class SkeletonCard extends StatefulWidget {
  const SkeletonCard({super.key});

  @override
  State<SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<SkeletonCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.4, end: 1).animate(_controller),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bar(width: 140, height: 16),
                SizedBox(height: 8),
                _Bar(width: 110, height: 12),
                SizedBox(height: 12),
                Row(
                  children: [
                    _Bar(width: 16, height: 16, round: true),
                    SizedBox(width: 8),
                    _Bar(width: 64, height: 12),
                  ],
                ),
                SizedBox(height: 12),
                _Bar(width: 92, height: 28, round: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, this.round = false});

  final double width;
  final double height;
  final bool round;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppTokens.outlineVariant,
        borderRadius: BorderRadius.circular(round ? 999 : 6),
      ),
    );
  }
}

/// Shows several animated placeholders with list spacing.
/// Usage: const SkeletonList(count: 4)
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          const SkeletonCard(),
        ],
      ],
    );
  }
}
