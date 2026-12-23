import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'components.dart';
import 'fields.dart';
import 'preview_accounts.dart';

class RecoveryScreen extends ConsumerStatefulWidget {
  const RecoveryScreen({super.key});
  @override
  ConsumerState<RecoveryScreen> createState() => _RecoveryState();
}

class _RecoveryState extends ConsumerState<RecoveryScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  PreviewRecovery? _challenge;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _back() {
    if (_challenge == null) {
      leaveAccountPage(context, fallback: '/sign-in');
      return;
    }
    _code.clear();
    _password.clear();
    _confirm.clear();
    setState(() {
      _error = null;
      _challenge = null;
    });
  }

  Future<void> _continue() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final challenge = _challenge;
    if (challenge == null) {
      setState(
        () => _challenge = ref.read(previewAccounts).beginRecovery(_email.text),
      );
    } else if (challenge.step == RecoveryStep.code) {
      setState(() => _error = challenge.verify(_code.text));
    } else if (challenge.step == RecoveryStep.password) {
      final error = challenge.reset(_password.text);
      if (error != null) {
        setState(() => _error = error);
        return;
      }
      _form.currentState!.reset();
      setState(() => _error = null);
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: const Color(0xffece9f6),
        showDragHandle: true,
        builder: (_) => const _ResetComplete(),
      );
      if (mounted) leaveAccountPage(context, fallback: '/sign-in');
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _challenge?.step;
    final title = switch (step) {
      null => 'Forgot Password',
      RecoveryStep.code => 'Email Verification',
      _ => 'Reset your password',
    };
    return PopScope(
      canPop: step == null || step == RecoveryStep.complete,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(30, 24, 30, 36),
                  child: Form(
                    key: _form,
                    child: Column(
                      children: [
                        AuthHeader(title, onBack: _back),
                        const SizedBox(height: 34),
                        if (step == null) ...[
                          const Text(
                            'Enter the email address for your demo account to get a password reset code.',
                            style: TextStyle(
                              fontSize: 16,
                              fontVariations: medium,
                            ),
                          ),
                          const SizedBox(height: 48),
                          AccountField(
                            'Email Address',
                            controller: _email,
                            hint: demoEmail,
                            validator: validateEmail,
                            keyboard: TextInputType.emailAddress,
                            leading: const Icon(
                              Icons.mail_outline,
                              color: Color(0xff518bff),
                            ),
                            onSubmit: _continue,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Local preview • No email will be sent',
                            textAlign: TextAlign.center,
                          ),
                        ] else if (step == RecoveryStep.code) ...[
                          const Text(
                            'Enter the four-digit code for',
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            _challenge!.maskedEmail,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontVariations: medium,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const SizedBox(height: 46),
                          _CodeInput(_code, onSubmit: _continue),
                          const SizedBox(height: 22),
                          Text(
                            'Demo code: ${_challenge!.previewCode}',
                            semanticsLabel:
                                'Demo code ${_challenge!.previewCode.split('').join(' ')}',
                            style: const TextStyle(fontVariations: bold),
                          ),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text('Didn’t receive the code?'),
                              TextButton(
                                onPressed: () {
                                  _code.clear();
                                  setState(() {
                                    _challenge!.resend();
                                    _error = null;
                                  });
                                },
                                child: const Text(
                                  'Resend',
                                  style: TextStyle(color: Color(0xffbe2537)),
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          const Text(
                            'Your new password must be different from the previous password.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontVariations: medium,
                            ),
                          ),
                          const SizedBox(height: 42),
                          PasswordField('Set Your New Password', _password),
                          const SizedBox(height: 30),
                          PasswordField(
                            'Confirm Password',
                            _confirm,
                            validator: (value) => value == _password.text
                                ? requiredValue(value)
                                : 'Passwords do not match',
                            onSubmit: _continue,
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 14),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 32),
                        PrimaryAction(
                          step == null || step == RecoveryStep.code
                              ? 'Continue'
                              : 'Done',
                          _continue,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One editable value supports paste, backspace and a single screen-reader focus.
class _CodeInput extends StatelessWidget {
  const _CodeInput(this.controller, {required this.onSubmit});
  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Four-digit verification code',
    child: Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                4,
                (i) => Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 68),
                      decoration: BoxDecoration(
                        color: const Color(0xffe6e7eb),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: value.text.length == i
                              ? const Color(0xff507bff)
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Center(
                          child: Text(
                            i < value.text.length ? value.text[i] : '',
                            style: const TextStyle(
                              fontSize: 19,
                              fontVariations: medium,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            showCursor: false,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            style: const TextStyle(color: Colors.transparent),
            decoration: const InputDecoration(border: InputBorder.none),
            onTap: () => controller.selection = TextSelection.collapsed(
              offset: controller.text.length,
            ),
            onSubmitted: (_) => onSubmit(),
          ),
        ),
      ],
    ),
  );
}

class _ResetComplete extends StatelessWidget {
  const _ResetComplete();
  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 50, 32, 58),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xff65617e)),
              ),
              child: const Icon(
                Icons.verified_outlined,
                size: 122,
                color: Color(0xff59536f),
              ),
            ),
            const SizedBox(height: 55),
            const Text(
              'Demo password changed.\nYou can now sign in.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontVariations: medium),
            ),
            const SizedBox(height: 36),
            FilledButton(
              onPressed: () => context.pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    ),
  );
}
