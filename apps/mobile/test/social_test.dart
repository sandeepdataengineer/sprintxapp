import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sprintx/features/social/inbox.dart';
import 'package:sprintx/features/social/models.dart';
import 'package:sprintx/features/social/publish.dart';
import 'package:sprintx/features/social/social_state.dart';

import 'account_test.dart' show openAccount;
import 'test_helpers.dart';

Future<void> enterHome(
  WidgetTester tester, {
  Size size = const Size(430, 932),
  double scale = 1,
}) async {
  await openAccount(tester, 'Sign In', size: size, scale: scale);
  await tap(tester, find.text('Fill demo credentials'));
  await tap(tester, find.text('Sign In'));
  expect(find.text('Trending Articles'), findsOneWidget);
}

Future<void> back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);
  test('Post photos accept a valid PNG and reject excessive sizes', () async {
    final data = await rootBundle.load('assets/images/bulbs.png');
    final bytes = Uint8List.fromList(Uint8List.sublistView(data));
    expect(await readPostPhoto(XFile.fromData(bytes)), bytes);

    // Simulate a PNG header advertising a 5000 × 4000 image.
    ByteData.sublistView(bytes)
      ..setUint32(16, 5000)
      ..setUint32(20, 4000);
    await expectLater(
      readPostPhoto(XFile.fromData(bytes)),
      throwsFormatException,
    );
    final oversized = XFile.fromData(Uint8List(5 * 1024 * 1024 + 1));
    await expectLater(readPostPhoto(oversized), throwsFormatException);
  });

  test('Read and archive state and declined requests are consistent', () {
    final container = ProviderContainer.test();
    final inbox = container.read(inboxProvider.notifier);
    inbox.archive(1);
    expect(container.read(inboxProvider).unread, {0});
    inbox.archive(1);
    expect(container.read(inboxProvider).archived, isEmpty);
    inbox.respond(false);
    inbox.respond(true);
    expect(container.read(inboxProvider).unread, isEmpty);
    expect(container.read(networkProvider).link('ashwin'), LinkStatus.none);
  });

  testWidgets('Filter feed, like, save, comment and return to the same feed', (
    tester,
  ) async {
    await enterHome(tester);
    await tap(tester, find.text('Investments'));
    expect(find.text(initialPosts.first.title), findsNothing);
    await tap(tester, find.text('What makes a seed round work?'));
    await tap(tester, find.text('39 likes'));
    expect(find.text('40 likes'), findsOneWidget);
    await tap(tester, find.byTooltip('Save'));
    await tester.enterText(find.byType(TextField), 'Useful advice');
    await tap(tester, find.byTooltip('Post comment'));
    expect(find.text('Useful advice'), findsOneWidget);
    await back(tester);
    expect(find.text(initialPosts.first.title), findsNothing);
    await tap(tester, find.text('Profile'));
    expect(find.text('What makes a seed round work?'), findsOneWidget);
  });

  testWidgets('Publish a local post then sign out and discard the session', (
    tester,
  ) async {
    await enterHome(tester);
    await tap(tester, find.text('Publish'));
    await tester.enterText(find.byType(TextField).first, 'A fresh start');
    await tester.enterText(
      find.byType(TextField).last,
      'Launching my first prototype.',
    );
    await tap(tester, find.text('Publish post'));
    expect(find.text('A fresh start'), findsOneWidget);
    await tap(tester, find.text('Profile'));
    expect(find.text('A fresh start'), findsOneWidget);
    await tap(tester, find.text('Sign out'));
    expect(find.text('Fill demo credentials'), findsOneWidget);
    await tap(tester, find.text('Fill demo credentials'));
    await tap(tester, find.text('Sign In'));
    expect(find.text('A fresh start'), findsNothing);
  });

  testWidgets('Search startups and use all four investor tabs', (tester) async {
    await enterHome(tester);
    await tap(tester, find.byTooltip('Search'));
    await tester.enterText(find.byType(TextField), 'bloom');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Bloom Robotics'));
    expect(find.textContaining('companion robots'), findsOneWidget);
    await back(tester);
    await tap(tester, find.text('Profile'));
    await tap(tester, find.text('James Ronald'));
    await tap(tester, find.text('Follow'));
    expect(find.text('Following'), findsOneWidget);
    expect(find.text('1209'), findsOneWidget);
    await tap(tester, find.text('Connect'));
    expect(find.text('Requested'), findsOneWidget);
    await tap(tester, find.text('Passion'));
    expect(find.text('Angel Investor'), findsOneWidget);
    await tap(tester, find.text('Community'));
    await tap(tester, find.text('Investor Hub'));
    await tap(tester, find.text('Request to join'));
    expect(find.text('Cancel request'), findsOneWidget);
    await tap(tester, find.text('Portfolio'));
    await tap(tester, find.text('Request Offer'));
    expect(find.text('Request noted'), findsOneWidget);
  });

  testWidgets('Accept updates Connections, filter and archive an inbox entry', (
    tester,
  ) async {
    await enterHome(tester);
    await tap(tester, find.byTooltip('Notifications'));
    await tap(tester, find.text('Accept'));
    expect(find.text('Accepted'), findsOneWidget);
    await tap(tester, find.textContaining('Mentions'));
    expect(find.text('Accepted'), findsNothing);
    await tester.drag(find.byType(Dismissible).first, const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(find.byType(Dismissible), findsOneWidget);
    await tap(tester, find.byTooltip('View archive'));
    await tap(tester, find.byTooltip('Restore'));
    expect(find.text('No notifications here.'), findsOneWidget);
    await back(tester);
    await tap(tester, find.text('Connections'));
    expect(find.text('Ashwin Bose'), findsOneWidget);
  });

  testWidgets(
    'Small viewport supports feed, inbox and profiles with larger text',
    (tester) async {
      await enterHome(tester, size: const Size(320, 568), scale: 1.6);
      await tap(tester, find.byTooltip('Notifications'));
      await back(tester);
      await tap(tester, find.text('Profile'));
      await tap(tester, find.text('James Ronald'));
      expect(find.text('Follow'), findsOneWidget);
      expect(find.text('Bio'), findsOneWidget);
    },
  );
}
