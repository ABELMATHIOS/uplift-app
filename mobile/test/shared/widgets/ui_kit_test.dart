import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/dev/component_gallery_page.dart';
import 'package:mobile/shared/widgets/app_button.dart';
import 'package:mobile/shared/widgets/app_status.dart';
import 'package:mobile/shared/widgets/app_text_field.dart';
import 'package:mobile/shared/widgets/empty_state.dart';
import 'package:mobile/shared/widgets/status_badge.dart';

Widget host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

void main() {
  group('AppButton', () {
    testWidgets('shows label and calls onPressed on tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(AppButton(label: 'Book', onPressed: () => taps++)),
      );

      expect(find.text('Book'), findsOneWidget);
      await tester.tap(find.text('Book'));
      expect(taps, 1);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(
        host(const AppButton(label: 'Book', onPressed: null)),
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    });

    testWidgets('loading shows a spinner and ignores taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          AppButton(label: 'Book', isLoading: true, onPressed: () => taps++),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      expect(taps, 0);
    });
  });

  group('AppTextField', () {
    testWidgets('shows the inline error text', (tester) async {
      await tester.pumpWidget(
        host(
          const AppTextField(label: 'Email', errorText: 'Enter a valid email'),
        ),
      );
      expect(find.text('Enter a valid email'), findsOneWidget);
    });

    testWidgets('calls onChanged when typing', (tester) async {
      String? value;
      await tester.pumpWidget(
        host(AppTextField(label: 'Email', onChanged: (text) => value = text)),
      );
      await tester.enterText(find.byType(TextField), 'a@b.com');
      expect(value, 'a@b.com');
    });

    testWidgets('can be disabled', (tester) async {
      await tester.pumpWidget(
        host(const AppTextField(label: 'Email', enabled: false)),
      );
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    });
  });

  group('StatusBadge', () {
    testWidgets('renders the label of every status', (tester) async {
      for (final status in AppStatus.values) {
        await tester.pumpWidget(host(StatusBadge(status)));
        expect(
          find.text(status.label),
          findsOneWidget,
          reason: 'missing label for $status',
        );
      }
    });
  });

  group('EmptyState', () {
    testWidgets('shows title and message without a button', (tester) async {
      await tester.pumpWidget(
        host(
          const EmptyState(icon: Icons.inbox, title: 'Nothing', message: 'Yet'),
        ),
      );
      expect(find.text('Nothing'), findsOneWidget);
      expect(find.text('Yet'), findsOneWidget);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('action button calls onAction', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          EmptyState(
            icon: Icons.inbox,
            title: 'Nothing',
            message: 'Yet',
            actionLabel: 'Go',
            onAction: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Go'));
      expect(taps, 1);
    });
  });

  testWidgets('gallery screen builds', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ComponentGalleryPage()));
    expect(find.text('Component gallery'), findsOneWidget);
  });
}
