import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:haq/app/theme.dart';

class CitationPill extends StatelessWidget {
  final String section;
  const CitationPill({super.key, required this.section});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: HaqTheme.accentPrimary.withOpacity(0.12),
          border: Border.all(color: HaqTheme.accentPrimary.withOpacity(0.5)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(section, style: GoogleFonts.jetBrainsMono(fontSize: 11, color: HaqTheme.accentPrimary, fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
            const Icon(Icons.info_outline, size: 12, color: HaqTheme.accentPrimary),
          ],
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    final details = {
      '§16': ('Deactivation Without Notice', 'Platforms must provide 14 days written notice before deactivating any gig worker account. Instant deactivations are prohibited under this section.'),
      '§15': ('Payment Deduction Protection', 'Platforms cannot deduct earnings without a valid documented reason and advance notice to the worker.'),
      '§22': ('Grievance Redressal Right', 'Every gig worker has the right to file a grievance. The platform must respond within 14 days. Failure to respond triggers automatic escalation.'),
      '§22(4)': ('14-Day Response Mandate', 'Once a grievance is filed with the IDRC, the platform has exactly 14 days to provide a written response.'),
      '§17': ('Penalties for Platforms', 'First violation: ₹5,000 fine. Subsequent violations: up to ₹1,00,000. This creates a financial incentive for platforms to comply.'),
      '§13': ('Worker Registration', 'Every platform-based gig worker must be registered with the Karnataka Welfare Board to access all protections.'),
    };

    final detail = details[section] ?? ('Karnataka Act 2025', 'This section of the Act protects gig workers in Karnataka.');

    showModalBottomSheet(
      context: context,
      backgroundColor: HaqTheme.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(4))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  color: HaqTheme.accentPrimary.withOpacity(0.15),
                  child: Text(section, style: GoogleFonts.bebasNeue(fontSize: 28, color: HaqTheme.accentPrimary)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text('Karnataka Act 2025', style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(detail.$1, style: GoogleFonts.bebasNeue(fontSize: 24, color: HaqTheme.textPrimary)),
            const SizedBox(height: 10),
            Text(detail.$2, style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, height: 1.6)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
