import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haq/app/theme.dart';

class HaqLoading extends StatelessWidget {
  const HaqLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Container(
            width: 20, height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: HaqTheme.accentPrimary,
              borderRadius: BorderRadius.circular(2),
            ),
          ).animate(onPlay: (c) => c.repeat())
           .fadeIn(delay: Duration(milliseconds: i * 180), duration: 300.ms)
           .then(delay: 300.ms)
           .fadeOut(duration: 300.ms);
        }),
      ),
    );
  }
}
