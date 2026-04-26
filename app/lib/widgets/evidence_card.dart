import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haq/app/theme.dart';
import 'dart:math';

class EvidenceCard extends StatelessWidget {
  final String imageUrl;
  final String summary;
  const EvidenceCard({super.key, required this.imageUrl, required this.summary});

  @override
  Widget build(BuildContext context) {
    final rotation = (Random().nextDouble() - 0.5) * 0.05;

    return Transform.rotate(
      angle: rotation,
      child: Card(
        color: HaqTheme.bgCard,
        child: Column(
          children: [
            Stack(
              children: [
                Image.network(imageUrl, height: 200, width: double.infinity, fit: BoxFit.cover),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Transform.rotate(
                    angle: pi / 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      color: HaqTheme.accentPrimary,
                      child: Text("EVIDENCE", style: GoogleFonts.bebasNeue(color: HaqTheme.bgPrimary)),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(summary, style: GoogleFonts.dmSans(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
