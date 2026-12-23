import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  testWidgets(
    'Next visits each illustration and stops at the account choices',
    (tester) async {
      await launch(tester);
      expect(find.bySemanticsLabel('SprintX'), findsOneWidget);
      await tap(tester, find.byTooltip('Start tour'));
      for (final image in [
        'idea',
        'launch',
        'hubs',
        'investors',
        'community',
      ]) {
        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
        expect(
          (svg.bytesLoader as SvgAssetLoader).assetName,
          'assets/images/$image.svg',
        );
        await tap(tester, find.text('Next'));
      }
      expect(find.text('Welcome To SprintX'), findsOneWidget);
      await tap(tester, find.text('Register'));
      expect(find.text('Create Your Account'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tap(tester, find.text('Sign In'));
      expect(find.text('Forgot Password?'), findsOneWidget);
      expect(find.byType(EditableText), findsNWidgets(2));
    },
  );

  testWidgets('Swipe, skip, back and restart preserve the right page', (
    tester,
  ) async {
    await launch(tester);
    await tap(tester, find.byTooltip('Start tour'));
    await tap(tester, find.text('Next'));
    await tester.fling(find.byType(PageView), const Offset(-320, 0), 500);
    await tester.pumpAndSettle();
    expect(find.textContaining('Hubs:'), findsOneWidget);
    await tap(tester, find.text('Skip'));
    expect(find.text('Register'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('Hubs:'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Start tour'));
    await tap(tester, find.text('Skip'));
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Controls are labeled and meet minimum Android target sizes', (
    tester,
  ) async {
    tester.view.padding = FakeViewPadding(top: 59, bottom: 34);
    await launch(tester);
    Future<void> checkTargets() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }

    await checkTargets();
    await tap(tester, find.byTooltip('Start tour'));
    await checkTargets();
    expect(find.bySemanticsLabel(RegExp(r'1 of 5')), findsOneWidget);
    await tap(tester, find.text('Skip'));
    await checkTargets();
  });

  testWidgets('Next honors reduced motion and swipe back returns to page one', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await launch(tester);
    await tap(tester, find.byTooltip('Start tour'));
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp(r'2 of 5')), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(320, 0), 500);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'1 of 5')), findsOneWidget);
  });

  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets('Controls remain reachable at $size with enlarged text', (
      tester,
    ) async {
      await launch(tester, size: size, scale: 2);
      await tap(tester, find.byTooltip('Start tour'));
      for (var page = 0; page < 5; page++) {
        await tap(tester, find.text('Next'));
        expect(tester.takeException(), isNull);
      }
      await tap(tester, find.text('Sign In'));
      expect(find.text('Forgot Password?'), findsOneWidget);
    });
  }
}
