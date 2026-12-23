import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/brand.dart';
import '../../app/theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth, 500.0);
        final insets = MediaQuery.paddingOf(context);
        return SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                constraints: BoxConstraints(minHeight: box.maxHeight * .25),
                padding: EdgeInsets.fromLTRB(16, insets.top + 16, 16, 40),
                alignment: Alignment.bottomCenter,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF1E5CDA), Color(0xFF1852C5)],
                  ),
                ),
                child: const Text(
                  'Welcome To SprintX',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Caveat',
                    fontSize: 38,
                    color: Colors.white,
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight * .75),
                child: Padding(
                  padding: EdgeInsets.only(top: 32, bottom: insets.bottom + 32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      SprintXLogo(size: width * .66),
                      SizedBox(
                        width: width * .69,
                        child: Column(
                          children: [
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: () => context.push('/register'),
                              child: const Text('Register'),
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: () => context.push('/sign-in'),
                              style: FilledButton.styleFrom(
                                backgroundColor: mint,
                                foregroundColor: ink,
                              ),
                              child: const Text('Sign In'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
