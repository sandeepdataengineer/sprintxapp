import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import 'components.dart';
import 'fields.dart';
import 'preview_accounts.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;

  @override
  void initState() {
    super.initState();
    final last = ref.read(previewAccounts).rememberedEmail;
    _remember = last != null;
    _email.text = last ?? '';
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final success = ref
        .read(previewAccounts)
        .signIn(_email.text, _password.text, remember: _remember);
    if (!success) {
      showNotice(context, 'Check your demo email and password.');
      return;
    }
    _form.currentState!.reset();
    _email.text = ref.read(previewAccounts).rememberedEmail ?? '';
    ScaffoldMessenger.of(context).clearSnackBars();
    context.go('/home');
  }

  void _sample() {
    _email.text = demoEmail;
    _password.text = demoPassword;
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final spacing = (height * .038).clamp(16.0, 36.0);
    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            ColoredBox(
              color: const Color(0xff2566ed),
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Form(
                      key: _form,
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: BackButton(
                              color: Colors.white,
                              onPressed: () => leaveAccountPage(context),
                            ),
                          ),
                          SizedBox(height: spacing * 1.1),
                          const Text(
                            'Sign in to your\nAccount',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 27,
                              height: 1.12,
                              fontVariations: bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Local preview • Use test data only',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white,
                              fontVariations: medium,
                            ),
                          ),
                          SizedBox(height: spacing * 1.24),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 44),
                            child: Column(
                              children: [
                                AccountField(
                                  'Email',
                                  controller: _email,
                                  light: true,
                                  keyboard: TextInputType.emailAddress,
                                  validator: validateEmail,
                                  hint: demoEmail,
                                ),
                                SizedBox(height: spacing * .65),
                                PasswordField(
                                  'Password',
                                  _password,
                                  light: true,
                                  validator: requiredValue,
                                  onSubmit: _signIn,
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    TextButton.icon(
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                        ),
                                      ),
                                      onPressed: () => setState(
                                        () => _remember = !_remember,
                                      ),
                                      icon: Icon(
                                        _remember
                                            ? Icons.check_box
                                            : Icons.check_box_outline_blank,
                                        size: 17,
                                      ),
                                      label: const Text(
                                        'Remember me',
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    TextButton(
                                      style: TextButton.styleFrom(
                                        foregroundColor: Colors.white,
                                      ),
                                      onPressed: () {
                                        _form.currentState!.reset();
                                        context.push('/recover');
                                      },
                                      child: const Text(
                                        'Forgot Password?',
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: spacing * 1.2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 44),
                    child: Column(
                      children: [
                        SizedBox(height: spacing * .55),
                        const Row(
                          children: [
                            Expanded(child: Divider(color: Color(0xffe7ecf4))),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Or',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xff697386),
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: Color(0xffe7ecf4))),
                          ],
                        ),
                        SizedBox(height: spacing * .65),
                        PrimaryAction('Sign In', _signIn),
                        TextButton(
                          onPressed: _sample,
                          child: const Text('Fill demo credentials'),
                        ),
                        const SizedBox(height: 6),
                        _ProviderButton(
                          'Google',
                          SvgPicture.asset(
                            'assets/images/google.svg',
                            width: 19,
                            height: 19,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const _ProviderButton(
                          'Facebook',
                          Icon(
                            Icons.facebook,
                            color: Color(0xff1877f2),
                            size: 21,
                          ),
                        ),
                        SizedBox(height: spacing * .5),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Don’t have an account?'),
                            TextButton(
                              onPressed: () =>
                                  context.pushReplacement('/register'),
                              child: const Text('Sign Up'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton(this.name, this.icon);
  final String name;
  final Widget icon;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      foregroundColor: ink,
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      side: const BorderSide(color: Color(0xffdce2ee), width: 1.5),
    ),
    onPressed: () =>
        showNotice(context, '$name sign-in is not connected in this preview.'),
    icon: icon,
    label: Text('Continue with $name', textAlign: TextAlign.center),
  );
}
