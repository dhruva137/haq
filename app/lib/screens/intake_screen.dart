import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haq/app/theme.dart';

class IntakeScreen extends StatelessWidget {
  const IntakeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Back hint
              GestureDetector(
                onTap: () => context.go('/'),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_back_ios, size: 14, color: HaqTheme.textSecondary),
                    Text('HOME', style: GoogleFonts.jetBrainsMono(fontSize: 11, color: HaqTheme.textSecondary, letterSpacing: 1.5)),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Text('WHAT', style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, letterSpacing: 2)),
              Text('HAPPENED?', style: GoogleFonts.bebasNeue(fontSize: 52, color: HaqTheme.accentPrimary, letterSpacing: 2)).animate().fadeIn().slideX(begin: -0.1),
              const SizedBox(height: 8),
              Text('Speak or type in your language. AI will extract the legal facts automatically.', style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, height: 1.5)).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 40),
              // Voice card
              _buildChoiceCard(
                context,
                index: 0,
                icon: Icons.mic,
                accentColor: HaqTheme.accentPrimary,
                title: 'SPEAK',
                subtitle: 'Kannada · Hindi · Tamil · Telugu · English',
                chip: 'FASTEST',
                chipColor: HaqTheme.accentPrimary,
                description: 'Record your voice. Gemini understands mixed languages (e.g. Kanglish).',
                onTap: () => context.push('/voice-intake'),
              ),
              const SizedBox(height: 16),
              // Text card
              _buildChoiceCard(
                context,
                index: 1,
                icon: Icons.edit_outlined,
                accentColor: HaqTheme.accentSecondary,
                title: 'TYPE',
                subtitle: 'Any language, any script',
                description: 'Type what happened. Works with Kannada script, Hindi, or English.',
                onTap: () => context.push('/grievance-review'),
              ),
              const Spacer(),
              // Bottom hint
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: HaqTheme.bgElevated,
                  border: Border.all(color: const Color(0xFF2A3D2C)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline, size: 14, color: HaqTheme.textSecondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Your identity is protected. We store only a hashed ID — no names or phone numbers in our database.',
                          style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary, height: 1.5)),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceCard(
    BuildContext context, {
    required int index,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required String description,
    String? chip,
    Color? chipColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: HaqTheme.bgElevated,
          border: Border.all(color: const Color(0xFF2A3D2C)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(
                children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: accentColor.withOpacity(0.3)),
                    ),
                    child: Icon(icon, color: accentColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(title, style: GoogleFonts.bebasNeue(fontSize: 28, color: HaqTheme.textPrimary, letterSpacing: 1.5)),
                            if (chip != null) ...[
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                color: chipColor?.withOpacity(0.2),
                                child: Text(chip, style: GoogleFonts.jetBrainsMono(fontSize: 8, color: chipColor, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ],
                        ),
                        Text(subtitle, style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: HaqTheme.textSecondary),
                ],
              ),
            ),
            // Description
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: const BoxDecoration(
                color: Color(0xFF0F1F12),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: Text(description, style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary, height: 1.5)),
            ),
          ],
        ),
      ).animate(delay: Duration(milliseconds: 200 + index * 150)).fadeIn().slideY(begin: 0.15),
    );
  }
}
