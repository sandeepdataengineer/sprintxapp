import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

const bold = [FontVariation('wght', 800)];
const medium = [FontVariation('wght', 550)];

void leaveAccountPage(BuildContext context, {String fallback = '/welcome'}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}

class AuthHeader extends StatelessWidget {
  const AuthHeader(this.title, {super.key, this.onBack});
  final String title;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: BackButton(onPressed: onBack ?? () => leaveAccountPage(context)),
      ),
      const SizedBox(height: 8),
      Semantics(
        header: true,
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: const LinearGradient(
            colors: [Color(0xff406fff), Color(0xffac57ef), Color(0xffed78a7)],
          ).createShader,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 30,
              height: 1.18,
              letterSpacing: -1,
              fontVariations: bold,
            ),
          ),
        ),
      ),
    ],
  );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(this.label, this.onPressed, {super.key});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(9),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xff3975ef), blue],
      ),
    ),
    child: FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}

void showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(content: Text(message)));
}
