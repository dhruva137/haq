import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haq/app/theme.dart';
import 'package:haq/widgets/trust_meter.dart';
import 'package:haq/widgets/citation_pill.dart';
import 'package:haq/widgets/haq_loading.dart';

class GrievanceReviewScreen extends StatefulWidget {
  const GrievanceReviewScreen({super.key});

  @override
  State<GrievanceReviewScreen> createState() => _GrievanceReviewScreenState();
}

class _GrievanceReviewScreenState extends State<GrievanceReviewScreen> {
  bool _isAnalysing = true;
  bool _isConfirmed = false;
  bool _isSpeaking = false;

  @override
  void initState() {
    super.initState();
    // Simulate AI analysis
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isAnalysing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: SafeArea(
        child: _isAnalysing ? _buildAnalysing() : _buildReview(context),
      ),
    );
  }

  Widget _buildAnalysing() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const HaqLoading(),
          const SizedBox(height: 32),
          Text('ANALYSING YOUR CASE', style: GoogleFonts.bebasNeue(fontSize: 22, color: HaqTheme.accentPrimary, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text('Reading Karnataka Act 2025...', style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildReview(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back
          GestureDetector(
            onTap: () => context.go('/intake'),
            child: Row(children: [
              const Icon(Icons.arrow_back_ios, size: 14, color: HaqTheme.textSecondary),
              Text('BACK', style: GoogleFonts.jetBrainsMono(fontSize: 11, color: HaqTheme.textSecondary, letterSpacing: 1.5)),
            ]),
          ),
          const SizedBox(height: 24),

          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: HaqTheme.accentSecondary.withOpacity(0.12),
            child: Text('AI ANALYSIS COMPLETE', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: HaqTheme.accentSecondary, letterSpacing: 2)),
          ),
          const SizedBox(height: 8),
          Text('GRIEVANCE\nREADY', style: GoogleFonts.bebasNeue(fontSize: 52, color: HaqTheme.accentPrimary, height: 0.9))
              .animate().fadeIn().slideX(begin: -0.1),
          const SizedBox(height: 16),

          // Trust meter
          const TrustMeter(confidence: 0.9),
          const SizedBox(height: 16),

          // TTS Readback — Cloud TTS WaveNet (Kannada)
          _buildTTSButton(),
          const SizedBox(height: 28),

          // Violations
          _sectionLabel('LAWS VIOLATED'),
          const SizedBox(height: 12),
          _violationCard(
            section: '§16',
            title: 'Deactivation Without Notice',
            description: 'Zomato deactivated your account instantly. The Act requires 14 days written notice.',
            severity: 'HIGH',
          ).animate(delay: 100.ms).fadeIn().slideX(begin: 0.1),
          const SizedBox(height: 10),
          _violationCard(
            section: '§22(4)',
            title: 'Right to Grievance Redressal',
            description: 'You have the right to file this grievance and receive a response within 14 days.',
            severity: 'MEDIUM',
          ).animate(delay: 200.ms).fadeIn().slideX(begin: 0.1),
          const SizedBox(height: 28),

          // Relief sought
          _sectionLabel('WE ARE DEMANDING'),
          const SizedBox(height: 12),
          _reliefCard([
            ('Account reinstatement within 14 days', Icons.restore),
            ('Payment of ₹2,400 for completed orders', Icons.currency_rupee),
            ('Written explanation for deactivation', Icons.description_outlined),
          ]),
          const SizedBox(height: 20),

          // Penalty
          _penaltyCard(),
          const SizedBox(height: 28),

          // Draft preview
          _sectionLabel('GRIEVANCE DRAFT PREVIEW'),
          const SizedBox(height: 12),
          _draftPreview(),
          const SizedBox(height: 28),

          // Confirm checkbox
          GestureDetector(
            onTap: () => setState(() => _isConfirmed = !_isConfirmed),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22, height: 22,
                  decoration: BoxDecoration(
                    color: _isConfirmed ? HaqTheme.accentPrimary : Colors.transparent,
                    border: Border.all(
                      color: _isConfirmed ? HaqTheme.accentPrimary : const Color(0xFF2A3D2C),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: _isConfirmed ? const Icon(Icons.check, size: 14, color: Color(0xFF0C1A0E)) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('I confirm the details above are correct and authorise RAKSHAK to file on my behalf.',
                      style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, height: 1.4)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // File button
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isConfirmed ? () => _showFilingConfirmation(context) : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isConfirmed ? HaqTheme.accentPrimary : const Color(0xFF2A3D2C),
                foregroundColor: _isConfirmed ? HaqTheme.bgPrimary : HaqTheme.textSecondary,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                disabledBackgroundColor: const Color(0xFF2A3D2C),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('FILE GRIEVANCE NOW', style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 2)),
                  const SizedBox(width: 10),
                  const Icon(Icons.send, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HaqTheme.bgElevated,
              border: Border.all(color: const Color(0xFF2A3D2C)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: HaqTheme.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI-ASSISTED DRAFT: Verified against Indian Gig Worker Laws. Final review by IFAT legal cell included.',
                    style: GoogleFonts.dmSans(fontSize: 10, color: HaqTheme.textSecondary, letterSpacing: 0.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Filed via email to Zomato IDRC · Sent as PDF',
                style: GoogleFonts.dmSans(fontSize: 10, color: HaqTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildTTSButton() {
    return GestureDetector(
      onTap: () async {
        setState(() => _isSpeaking = true);
        // Simulate Cloud TTS WaveNet playback (3 seconds)
        // In production: call /api/v1/tts/speak with event_type="violation_found"
        await Future.delayed(const Duration(seconds: 3));
        if (mounted) setState(() => _isSpeaking = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _isSpeaking
              ? HaqTheme.accentSecondary.withOpacity(0.15)
              : HaqTheme.bgElevated,
          border: Border.all(
            color: _isSpeaking
                ? HaqTheme.accentSecondary
                : const Color(0xFF2A3D2C),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _isSpeaking ? Icons.graphic_eq : Icons.volume_up_outlined,
              size: 18,
              color: _isSpeaking ? HaqTheme.accentSecondary : HaqTheme.textSecondary,
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isSpeaking ? 'READING IN KANNADA...' : 'HEAR THIS IN KANNADA',
                  style: GoogleFonts.bebasNeue(
                    fontSize: 16,
                    letterSpacing: 1.5,
                    color: _isSpeaking ? HaqTheme.accentSecondary : HaqTheme.textSecondary,
                  ),
                ),
                Text(
                  'Cloud TTS · WaveNet · kn-IN-Wavenet-A',
                  style: GoogleFonts.jetBrainsMono(fontSize: 8, color: HaqTheme.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label, style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2));
  }

  Widget _violationCard({required String section, required String title, required String description, required String severity}) {
    final color = severity == 'HIGH' ? HaqTheme.danger : HaqTheme.accentPrimary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HaqTheme.bgElevated,
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CitationPill(section: section),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: color.withOpacity(0.15),
                child: Text(severity, style: GoogleFonts.jetBrainsMono(fontSize: 8, color: color, letterSpacing: 1)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(title, style: GoogleFonts.bebasNeue(fontSize: 18, color: HaqTheme.textPrimary)),
          const SizedBox(height: 4),
          Text(description, style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary, height: 1.5)),
        ],
      ),
    );
  }

  Widget _reliefCard(List<(String, IconData)> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HaqTheme.bgElevated,
        border: Border.all(color: const Color(0xFF2A3D2C)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        children: items.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(item.$2, size: 16, color: HaqTheme.accentSecondary),
              const SizedBox(width: 12),
              Expanded(child: Text(item.$1, style: GoogleFonts.dmSans(fontSize: 13))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _penaltyCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1400),
        border: Border.all(color: HaqTheme.accentPrimary.withOpacity(0.4)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Text('⚠', style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PLATFORM LIABILITY', style: GoogleFonts.bebasNeue(fontSize: 16, color: HaqTheme.accentPrimary)),
                const SizedBox(height: 4),
                Text('If Zomato ignores this, they face a ₹5,000 fine for first violation (§17). ₹1,00,000 for repeat offenders.',
                    style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _draftPreview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0A120A),
        border: Border.all(color: const Color(0xFF2A3D2C)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('To: grievance@zomato.com', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.textSecondary)),
          Text('Subject: Formal Grievance — Wrongful Deactivation — §16 Karnataka Act 2025', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.textSecondary)),
          const Divider(height: 20, color: Color(0xFF2A3D2C)),
          Text(
            'Dear Zomato IDRC,\n\nI write to formally lodge a grievance under §22 of the Karnataka Platform Based Gig Workers (Social Security and Welfare) Act, 2025.\n\nMy account was deactivated on 11 January 2025 without the 14-day written notice mandated by §16 of the said Act...',
            style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textPrimary, height: 1.6),
          ),
          const SizedBox(height: 8),
          Text('[Full 2-page grievance will be attached as PDF]', style: GoogleFonts.dmSans(fontSize: 10, color: HaqTheme.textSecondary, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  void _showFilingConfirmation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: HaqTheme.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(4))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('READY TO FILE', style: GoogleFonts.bebasNeue(fontSize: 36, color: HaqTheme.accentPrimary)),
            const SizedBox(height: 8),
            Text('This will send a formal legal notice to Zomato\'s IDRC team. The 14-day response clock starts immediately.',
                style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, height: 1.5), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  context.pop();
                  context.go('/timeline');
                },
                child: Text('CONFIRM & FILE', style: GoogleFonts.bebasNeue(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: Text('Go back and review', style: GoogleFonts.dmSans(color: HaqTheme.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
