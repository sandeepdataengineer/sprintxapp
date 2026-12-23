import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SprintXLogo extends StatelessWidget {
  const SprintXLogo({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white,
    ),
    padding: EdgeInsets.all(size * .055),
    child: SvgPicture.asset(
      'assets/images/sprintx.svg',
      semanticsLabel: 'SprintX',
    ),
  );
}
