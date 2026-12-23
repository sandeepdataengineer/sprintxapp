import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprintx/features/auth/preview_accounts.dart';
import 'package:sprintx/features/auth/fields.dart';

import 'test_helpers.dart';

Future<void> openAccount(
  WidgetTester tester,
  String action, {
  Size size = const Size(430, 932),
  double scale = 1,
}) async {
  await launch(tester, size: size, scale: scale);
  await tap(tester, find.byTooltip('Start tour'));
  await tap(tester, find.text('Skip'));
  await tap(tester, find.text(action));
}

Finder field(String label) => find.descendant(
  of: find.byWidgetPredicate((w) => w is AccountField && w.label == label),
  matching: find.byType(TextField),
);

Future<void> fill(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), value);
  await tester.pumpAndSettle();
}

String code(WidgetTester tester) => tester
    .widget<Text>(find.textContaining('Demo code:'))
    .data!
    .split(' ')
    .last;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadFonts);

  test(
    'Preview registration is case insensitive, session-only and remembers only an opted-in email',
    () {
      final accounts = PreviewAccounts();
      expect(accounts.register(' Test@example.com ', 'password1'), isTrue);
      expect(accounts.register('test@example.com', 'password2'), isFalse);
      expect(
        accounts.signIn('test@example.com', 'password2', remember: true),
        isFalse,
      );
      expect(accounts.rememberedEmail, isNull);
      expect(
        accounts.signIn('test@example.com', 'password1', remember: true),
        isTrue,
      );
      expect(accounts.rememberedEmail, 'test@example.com');
      expect(
        accounts.signIn('test@example.com', 'password1', remember: false),
        isTrue,
      );
      expect(accounts.rememberedEmail, isNull);
      expect(
        PreviewAccounts().signIn(
          'test@example.com',
          'password1',
          remember: false,
        ),
        isFalse,
      );
    },
  );

  test(
    'Unverified, unknown, repeated and reused reset attempts never change credentials',
    () {
      final accounts = PreviewAccounts();
      final unknown = accounts.beginRecovery('missing@example.com');
      expect(unknown.verify(unknown.previewCode), isNotNull);
      final flow = accounts.beginRecovery(demoEmail);
      expect(flow.reset('ignored1'), isNotNull);
      final original = flow.previewCode;
      flow.resend();
      expect(flow.verify(original), isNotNull);
      expect(flow.verify(flow.previewCode), isNull);
      expect(flow.reset(demoPassword), isNotNull);
      expect(flow.reset('changed1'), isNull);
      expect(flow.reset('ignored2'), isNotNull);
      expect(accounts.signIn(demoEmail, 'changed1', remember: false), isTrue);
    },
  );

  testWidgets(
    'Sign in validates, toggles password and accepts sample account',
    (tester) async {
      await openAccount(tester, 'Sign In');
      await tap(tester, find.text('Sign In'));
      expect(find.text('Enter a valid email address'), findsOneWidget);
      await tap(tester, find.text('Fill demo credentials'));
      expect(tester.widget<TextField>(field('Password')).obscureText, isTrue);
      await tap(tester, find.byTooltip('Show password'));
      expect(tester.widget<TextField>(field('Password')).obscureText, isFalse);
      await tap(tester, find.text('Sign In'));
      expect(find.text('Trending Articles'), findsOneWidget);
    },
  );

  testWidgets('Create a demo account, pick a date and sign in', (tester) async {
    await openAccount(tester, 'Register');
    await tap(tester, find.text('Register'));
    expect(find.text('Required'), findsWidgets);
    await fill(tester, 'First Name', 'Test');
    await fill(tester, 'Last Name', 'User');
    await fill(tester, 'Username', 'testuser');
    await fill(tester, 'Email', 'local@example.com');
    await tap(tester, field('Date of Birth'));
    await tap(tester, find.text('OK'));
    await fill(tester, 'Phone Number', '1234567890');
    await fill(tester, 'Set Your Password', 'Local-test1');
    await tap(tester, find.text('Register'));
    expect(find.text('Forgot Password?'), findsOneWidget);
    await fill(tester, 'Email', 'local@example.com');
    await fill(tester, 'Password', 'Local-test1');
    await tap(tester, find.text('Sign In'));
    expect(find.text('Trending Articles'), findsOneWidget);
  });

  testWidgets(
    'Recovery checks code, replaces password and returns to sign-in',
    (tester) async {
      await openAccount(tester, 'Sign In');
      await tap(tester, find.text('Forgot Password?'));
      await fill(tester, 'Email Address', demoEmail);
      await tap(tester, find.text('Continue'));
      expect(find.text('d••••@example.com'), findsOneWidget);
      final oldCode = code(tester);
      await tap(tester, find.text('Resend'));
      await tester.enterText(find.byType(TextField), oldCode);
      await tap(tester, find.text('Continue'));
      expect(find.textContaining('Check the code'), findsOneWidget);
      await tester.enterText(find.byType(TextField), code(tester));
      await tap(tester, find.text('Continue'));
      await fill(tester, 'Set Your New Password', 'New-password');
      await fill(tester, 'Confirm Password', 'Mismatch');
      await tap(tester, find.text('Done'));
      expect(find.text('Passwords do not match'), findsOneWidget);
      await fill(tester, 'Confirm Password', 'New-password');
      await tap(tester, find.text('Done'));
      expect(find.textContaining('Demo password changed'), findsOneWidget);
      await tap(tester, find.text('Done').last);
      await tap(tester, find.text('Fill demo credentials'));
      await tap(tester, find.text('Sign In'));
      expect(find.text('Check your demo email and password.'), findsOneWidget);
      await fill(tester, 'Password', 'New-password');
      await tap(tester, find.text('Sign In'));
      expect(find.text('Trending Articles'), findsOneWidget);
    },
  );

  testWidgets('Small phone with enlarged text can switch between forms', (
    tester,
  ) async {
    await openAccount(tester, 'Sign In', size: const Size(320, 568), scale: 2);
    await tap(tester, find.text('Sign Up'));
    await tap(tester, find.text('Register'));
    await tap(tester, find.text('Login'));
    await tap(tester, find.text('Forgot Password?'));
    await fill(tester, 'Email Address', demoEmail);
    await tap(tester, find.text('Continue'));
    await tester.enterText(find.byType(TextField), code(tester));
    await tap(tester, find.text('Continue'));
    expect(find.text('Reset your password'), findsOneWidget);
  });
}
