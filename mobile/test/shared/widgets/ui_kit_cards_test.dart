import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/shared/widgets/app_button.dart';
import 'package:mobile/shared/widgets/app_status.dart';
import 'package:mobile/shared/widgets/booking_summary_card.dart';
import 'package:mobile/shared/widgets/full_screen_retry.dart';
import 'package:mobile/shared/widgets/skeleton_card.dart';
import 'package:mobile/shared/widgets/status_badge.dart';
import 'package:mobile/shared/widgets/tutor_card.dart';

Widget host(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

TutorCard tutorCard({
  String name = 'Abel T.',
  String subtitle = 'Math · Grade 10',
  double? ratingAvg = 4.8,
  int ratingCount = 12,
  List<TutorMethod> methods = const [TutorMethod.online],
  bool verified = true,
  bool topRated = false,
  VoidCallback? onTap,
}) {
  return TutorCard(
    avatar: const CircleAvatar(radius: 28, child: Text('AT')),
    name: name,
    subtitle: subtitle,
    ratingAvg: ratingAvg,
    ratingCount: ratingCount,
    priceText: 'ETB 300/hr',
    methods: methods,
    verified: verified,
    topRated: topRated,
    onTap: onTap,
  );
}

BookingSummaryCard bookingCard({
  String whenText = '12 Nov 2026 · 4:00 PM',
  AppStatus status = AppStatus.confirmed,
  VoidCallback? onTap,
}) {
  return BookingSummaryCard(
    avatar: const CircleAvatar(radius: 24, child: Text('AT')),
    personName: 'Abel T.',
    subtitle: 'Math · Grade 10',
    whenText: whenText,
    detailText: '60 minutes · Online',
    status: status,
    onTap: onTap,
  );
}

void main() {
  group('TutorCard', () {
    testWidgets('shows name, subtitle, rating, price and method chips', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          tutorCard(methods: const [TutorMethod.online, TutorMethod.inPerson]),
        ),
      );
      expect(find.text('Abel T.'), findsOneWidget);
      expect(find.text('Math · Grade 10'), findsOneWidget);
      expect(find.text('4.8 (12)'), findsOneWidget);
      expect(find.text('ETB 300/hr'), findsOneWidget);
      expect(find.text('Online'), findsOneWidget);
      expect(find.text('In person'), findsOneWidget);
    });

    testWidgets('shows Verified by default and Top rated only when asked', (
      tester,
    ) async {
      await tester.pumpWidget(host(tutorCard()));
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('Top rated'), findsNothing);

      await tester.pumpWidget(host(tutorCard(topRated: true, verified: false)));
      expect(find.text('Verified'), findsNothing);
      expect(find.text('Top rated'), findsOneWidget);
    });

    testWidgets('a tutor without reviews shows New tutor instead of a rating', (
      tester,
    ) async {
      await tester.pumpWidget(host(tutorCard(ratingAvg: null, ratingCount: 0)));
      expect(find.text('New tutor'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsNothing);
    });

    testWidgets('a rating with zero reviews still shows New tutor', (
      tester,
    ) async {
      await tester.pumpWidget(host(tutorCard(ratingAvg: 0, ratingCount: 0)));
      expect(find.text('New tutor'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(tutorCard(onTap: () => taps++)));
      await tester.tap(find.text('Abel T.'));
      expect(taps, 1);
    });

    testWidgets('long text does not overflow at 390 px width', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        host(
          tutorCard(
            name: 'A very long tutor name that keeps going and going and going',
            subtitle:
                'Mathematics, Physics, Chemistry, Biology, English, History',
            methods: const [TutorMethod.online, TutorMethod.inPerson],
            topRated: true,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('BookingSummaryCard', () {
    testWidgets('shows the booking details and the status badge', (
      tester,
    ) async {
      await tester.pumpWidget(host(bookingCard()));
      expect(find.text('Abel T.'), findsOneWidget);
      expect(find.text('Math · Grade 10'), findsOneWidget);
      expect(find.text('12 Nov 2026 · 4:00 PM'), findsOneWidget);
      expect(find.text('60 minutes · Online'), findsOneWidget);
      expect(find.byType(StatusBadge), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
    });

    testWidgets('shows the label of the status it was given', (tester) async {
      await tester.pumpWidget(host(bookingCard(status: AppStatus.accepted)));
      expect(find.text('Awaiting payment'), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(host(bookingCard(onTap: () => taps++)));
      await tester.tap(find.text('12 Nov 2026 · 4:00 PM'));
      expect(taps, 1);
    });

    testWidgets('long text does not overflow at 390 px width', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        host(
          bookingCard(
            whenText:
                'Wednesday 12 November 2026 · 4:00 PM to 6:00 PM, a long one',
            status: AppStatus.cancellationUnderReview,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('FullScreenRetry', () {
    testWidgets('shows title, message and calls onRetry', (tester) async {
      var retries = 0;
      await tester.pumpWidget(host(FullScreenRetry(onRetry: () => retries++)));
      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Check your connection and try again.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });

    testWidgets('while retrying it shows a spinner and ignores taps', (
      tester,
    ) async {
      var retries = 0;
      await tester.pumpWidget(
        host(FullScreenRetry(onRetry: () => retries++, isRetrying: true)),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(AppButton), warnIfMissed: false);
      expect(retries, 0);
    });

    testWidgets('uses the texts it is given', (tester) async {
      await tester.pumpWidget(
        host(
          FullScreenRetry(
            onRetry: () {},
            title: "Couldn't load bookings",
            message: 'Please try again.',
            retryLabel: 'Reload',
          ),
        ),
      );
      expect(find.text("Couldn't load bookings"), findsOneWidget);
      expect(find.text('Please try again.'), findsOneWidget);
      expect(find.text('Reload'), findsOneWidget);
    });
  });

  group('SkeletonCard', () {
    testWidgets('builds and animates without errors', (tester) async {
      await tester.pumpWidget(host(const SkeletonCard()));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(SkeletonCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SkeletonList shows the requested number of cards', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(host(const SkeletonList(count: 4)));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(SkeletonCard), findsNWidgets(4));
      expect(tester.takeException(), isNull);
    });
  });
}
