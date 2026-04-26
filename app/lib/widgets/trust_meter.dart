import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haq/app/theme.dart';

class TrustMeter extends StatelessWidget {
  final double confidence;
  const TrustMeter({super.key, required this.confidence});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String label;
    final String sublabel;

    if (confidence >= 0.85) {
      color = HaqTheme.accentSecondary;
      label = 'HIGH CONFIDENCE';
      sublabel = 'Strong legal grounds · Safe to file';
    } else if (confidence >= 0.65) {
      color = HaqTheme.accentPrimary;
      label = 'GOOD CONFIDENCE';
      sublabel = 'Recommended to file · May need review';
    } else {
      color = HaqTheme.danger;
      label = 'NEEDS REVIEW';
      sublabel = 'Please review before filing';
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AI CONFIDENCE', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: color, letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text(label, style: GoogleFonts.bebasNeue(fontSize: 22, color: color, letterSpacing: 1.5)),
                    Text(sublabel, style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary)),
                  ],
                ),
              ),
              Text('${(confidence * 100).toInt()}%', style: GoogleFonts.bebasNeue(fontSize: 40, color: color)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: confidence,
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 8),
          Text('Verified against Karnataka Act 2025 · Gemini Pro analysis',
              style: GoogleFonts.dmSans(fontSize: 10, color: HaqTheme.textSecondary)),
        ],
      ),
    );
  }
}
