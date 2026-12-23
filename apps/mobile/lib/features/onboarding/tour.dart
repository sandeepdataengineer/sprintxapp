import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';
import 'phone_frame.dart';

const _journey = 'Set Up, Connect, And Kickstart Your Startup Journey!';
const _slides = [
  (image: 'idea', caption: _journey),
  (image: 'launch', caption: _journey),
  (
    image: 'hubs',
    caption: 'Hubs: Empowering Collaboration, Fueling Startup Growth!',
  ),
  (
    image: 'investors',
    caption: 'Investors: Discover Potential, Fund Innovation, Drive Success!',
  ),
  (
    image: 'community',
    caption: 'Discover The Amazing Benefits Of Joining Our Community!',
  ),
];

class TourScreen extends StatefulWidget {
  const TourScreen({super.key, required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<TourScreen> createState() => _TourScreenState();
}

class _TourScreenState extends State<TourScreen> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_pages.position.isScrollingNotifier.value) return;
    final index = _pages.page!.round();
    if (index == _slides.length - 1) {
      widget.onFinish();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(index + 1);
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: LayoutBuilder(
      builder: (context, box) {
        final width = math.min(box.maxWidth, 500.0);
        final safe = MediaQuery.paddingOf(context);
        final footer = math.max(box.maxHeight * .275, safe.bottom + 112);
        final captionStyle = Theme.of(context).textTheme.headlineSmall!;
        // Keep the phone and footer stationary across captions of different lengths.
        final textPainter = TextPainter(
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        );
        double captionHeight = 0;
        for (final slide in _slides) {
          textPainter.text = TextSpan(text: slide.caption, style: captionStyle);
          textPainter.layout(maxWidth: width * .765);
          captionHeight = math.max(captionHeight, textPainter.height);
        }
        textPainter.dispose();
        final height = math.max(
          box.maxHeight,
          safe.top + width * .56 + 132 + captionHeight + footer,
        );
        return SingleChildScrollView(
          child: SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                Positioned(
                  top: math.max(height * .105, safe.top + 8),
                  width: width * .88,
                  bottom: footer * .68,
                  child: const PhoneFrame(),
                ),
                Positioned.fill(
                  bottom: footer,
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _slides.length,
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return Center(
                        child: SizedBox(
                          width: width * .765,
                          child: Column(
                            children: [
                              const Spacer(flex: 6),
                              SvgPicture.asset(
                                'assets/images/${slide.image}.svg',
                                width: width * .56,
                                height: width * .56,
                                excludeFromSemantics: true,
                              ),
                              const Spacer(),
                              Text(
                                slide.caption,
                                semanticsLabel:
                                    '${index + 1} of ${_slides.length}. ${slide.caption}',
                                textAlign: TextAlign.center,
                                style: captionStyle,
                              ),
                              const Spacer(),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: footer,
                  child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(26),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xF0386CFF), Color(0xFF96FAC7)],
                      ),
                    ),
                    alignment: Alignment.bottomCenter,
                    padding: EdgeInsets.only(bottom: safe.bottom + 32),
                    child: SizedBox(
                      width: width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _TourButton(
                            label: 'Skip',
                            icon: Icons.keyboard_double_arrow_right,
                            onTap: widget.onFinish,
                          ),
                          _TourButton(
                            label: 'Next',
                            icon: Icons.chevron_right,
                            onTap: _next,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class _TourButton extends StatelessWidget {
  const _TourButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onTap,
    iconAlignment: IconAlignment.end,
    label: Text(label),
    icon: Icon(icon),
    style: TextButton.styleFrom(
      minimumSize: const Size(88, 48),
      foregroundColor: ink,
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 19,
        fontWeight: FontWeight.w500,
        fontVariations: [FontVariation("wght", 500)],
      ),
    ),
  );
}
