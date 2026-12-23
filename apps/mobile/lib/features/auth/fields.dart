import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme.dart';

String? requiredValue(String? value) =>
    value == null || value.trim().isEmpty ? 'Required' : null;

String? validateEmail(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter a valid email address';

String? validatePassword(String? value) =>
    (value?.trim().length ?? 0) < 8 ? 'Use at least 8 characters' : null;

String? validatePhone(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length >= 7 && digits.length <= 14
      ? null
      : 'Check phone number';
}

class AccountField extends StatelessWidget {
  const AccountField(
    this.label, {
    super.key,
    this.controller,
    this.hint,
    this.validator = requiredValue,
    this.keyboard,
    this.obscure = false,
    this.onTap,
    this.trailing,
    this.leading,
    this.light = false,
    this.onSubmit,
  });
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboard;
  final bool obscure, light;
  final VoidCallback? onTap, onSubmit;
  final Widget? trailing, leading;

  @override
  Widget build(BuildContext context) {
    final phone = keyboard == TextInputType.phone;
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(9),
      borderSide: BorderSide(
        color: light ? Colors.white : const Color(0xffe0e3ec),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontVariations: const [FontVariation('wght', 600)],
            color: light ? Colors.white : ink,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            onTap: onTap,
            readOnly: onTap != null,
            autocorrect: false,
            enableSuggestions: false,
            autofillHints: null,
            keyboardType: keyboard,
            inputFormatters: phone
                ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ()-]'))]
                : null,
            obscureText: obscure,
            textInputAction: onSubmit == null
                ? TextInputAction.next
                : TextInputAction.done,
            onFieldSubmitted: onSubmit == null ? null : (_) => onSubmit!(),
            validator: validator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: const TextStyle(
              fontSize: 15,
              color: ink,
              fontVariations: [FontVariation('wght', 500)],
            ),
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: const TextStyle(
                color: Color(0xff707685),
                fontSize: 14,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              prefixIcon: leading,
              suffixIcon: trailing,
              enabledBorder: outline,
              border: outline,
              focusedBorder: outline.copyWith(
                borderSide: const BorderSide(color: blue, width: 1.6),
              ),
              errorStyle: TextStyle(
                color: light ? Colors.white : const Color(0xffb3261e),
                fontWeight: FontWeight.w600,
              ),
              errorMaxLines: 3,
            ),
          ),
        ),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField(
    this.label,
    this.controller, {
    super.key,
    this.light = false,
    this.validator = validatePassword,
    this.onSubmit,
  });
  final String label;
  final TextEditingController controller;
  final bool light;
  final FormFieldValidator<String> validator;
  final VoidCallback? onSubmit;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool hidden = true;
  @override
  Widget build(BuildContext context) => AccountField(
    widget.label,
    controller: widget.controller,
    light: widget.light,
    validator: widget.validator,
    keyboard: TextInputType.visiblePassword,
    obscure: hidden,
    onSubmit: widget.onSubmit,
    trailing: IconButton(
      tooltip: hidden ? 'Show password' : 'Hide password',
      icon: Icon(
        hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 19,
        color: const Color(0xff697386),
      ),
      onPressed: () => setState(() => hidden = !hidden),
    ),
  );
}
