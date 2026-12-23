import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'components.dart';
import 'fields.dart';
import 'preview_accounts.dart';

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});
  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationState();
}

class _RegistrationState extends ConsumerState<RegistrationScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _birthday = TextEditingController();
  DateTime? _date;
  String _prefix = '+91';

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _birthday.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(today.year - 20),
      firstDate: DateTime(1900),
      lastDate: today,
      helpText: 'Date of birth',
      initialDatePickerMode: DatePickerMode.year,
    );
    if (!mounted || day == null) return;
    _date = day;
    _birthday.text = MaterialLocalizations.of(context).formatMediumDate(day);
  }

  void _register() {
    if (!_form.currentState!.validate()) return;
    if (!ref.read(previewAccounts).register(_email.text, _password.text)) {
      showNotice(context, 'That email is already registered in this preview.');
      return;
    }
    _form.currentState!.reset();
    context.pushReplacement('/sign-in');
    showNotice(context, 'Demo account created. Sign in with your test email.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          colors: [Color(0xffa9a4fc), Color(0xffefedff), Colors.white],
          radius: .67,
          center: Alignment(0, .04),
        ),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xaa7395ff), Color(0x7593e6ff), Color(0x00ffffff)],
            radius: .57,
            center: Alignment(0, -1),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 14, 28, 30),
                  child: Form(
                    key: _form,
                    child: Column(
                      children: [
                        const AuthHeader('Create Your Account'),
                        const SizedBox(height: 14),
                        const Text(
                          'Local preview • Use test data only',
                          textAlign: TextAlign.center,
                        ),
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const Text('Already have an account?'),
                            TextButton(
                              onPressed: () =>
                                  context.pushReplacement('/sign-in'),
                              child: const Text('Login'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        LayoutBuilder(
                          builder: (context, box) {
                            const first = AccountField('First Name');
                            const last = AccountField('Last Name');
                            if (box.maxWidth < 290 ||
                                MediaQuery.textScalerOf(context).scale(13) >
                                    19) {
                              return const Column(
                                children: [first, SizedBox(height: 14), last],
                              );
                            }
                            return const Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: first),
                                SizedBox(width: 12),
                                Expanded(child: last),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        const AccountField('Username'),
                        const SizedBox(height: 14),
                        AccountField(
                          'Email',
                          controller: _email,
                          validator: validateEmail,
                          keyboard: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 14),
                        AccountField(
                          'Date of Birth',
                          controller: _birthday,
                          onTap: _pickDate,
                          trailing: const Icon(
                            Icons.calendar_month_outlined,
                            size: 18,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AccountField(
                          'Phone Number',
                          keyboard: TextInputType.phone,
                          validator: validatePhone,
                          leading: Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _prefix,
                                items:
                                    const [
                                          '+91',
                                          '+1',
                                          '+44',
                                          '+61',
                                          '+65',
                                          '+971',
                                          '+49',
                                          '+33',
                                          '+81',
                                        ]
                                        .map(
                                          (p) => DropdownMenuItem(
                                            value: p,
                                            child: Text(p),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (p) => setState(() => _prefix = p!),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        PasswordField(
                          'Set Your Password',
                          _password,
                          onSubmit: _register,
                        ),
                        const SizedBox(height: 26),
                        PrimaryAction('Register', _register),
                      ],
                    ),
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
