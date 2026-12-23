import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../app/brand.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, required this.onStart});
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF5F7F9),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final width = math.min(box.maxWidth, 500.0);
          return SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: width,
                child: Column(
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: math.max(0, box.maxHeight - 100),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          SprintXLogo(size: width * .57),
                          SizedBox(height: width * .21),
                          SizedBox(
                            width: width * .92,
                            child: Text(
                              'Where Startups Take\nFlight! Worldwide',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 8,
                          right: 34,
                          bottom: 42,
                        ),
                        child: IconButton(
                          onPressed: onStart,
                          tooltip: 'Start tour',
                          iconSize: 34,
                          color: const Color(0xFF67559F),
                          icon: const Icon(Icons.arrow_forward),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
