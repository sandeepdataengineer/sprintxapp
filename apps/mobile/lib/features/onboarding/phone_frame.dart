import 'package:flutter/material.dart';

/// Decorative handset behind the tour. The content remains native Flutter UI.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFEDF1F6), Color(0xFFCBD6E7)],
      ),
      borderRadius: BorderRadius.circular(54),
    ),
    child: Padding(
      padding: const EdgeInsets.all(17),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(38),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: FractionallySizedBox(
            widthFactor: .53,
            child: Container(
              height: 22,
              decoration: const BoxDecoration(
                color: Color(0xFFE5EAF2),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 54,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CircleAvatar(radius: 3, backgroundColor: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
