import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haq/app/theme.dart';
import 'package:haq/widgets/citation_pill.dart';

class EducationScreen extends StatefulWidget {
  const EducationScreen({super.key});

  @override
  State<EducationScreen> createState() => _EducationScreenState();
}

class _EducationScreenState extends State<EducationScreen> {
  int _expandedIndex = 0;

  final List<_RightItem> rights = const [
    _RightItem(
      section: '§13',
      title: 'Registration',
      subtitle: 'Your right to be registered',
      description: 'Every gig worker must be registered with the Karnataka Welfare Board. Registration gives you a unique ID and access to all social security benefits under this Act.',
      actionText: 'REGISTER NOW',
      icon: Icons.badge_outlined,
    ),
    _RightItem(
      section: '§15',
      title: 'Payment Protection',
      subtitle: 'No deductions without reason',
      description: 'Platforms cannot deduct money from your earnings without a valid, documented reason and proper advance notice. Any unexplained deduction is illegal.',
      actionText: 'FILE PAYMENT CASE',
      icon: Icons.currency_rupee,
    ),
    _RightItem(
      section: '§16',
      title: 'Deactivation Notice',
      subtitle: '14 days notice — no exceptions',
      description: 'Platforms must give you 14 days written notice before deactivating your account. No platform can block you instantly — this is the law. If they do, file a case immediately.',
      actionText: 'FILE DEACTIVATION CASE',
      icon: Icons.timer_outlined,
      highlighted: true,
    ),
    _RightItem(
      section: '§17',
      title: 'Penalties',
      subtitle: 'Platforms face fines for violations',
      description: '₹5,000 fine for first violation. ₹1,00,000 for repeated violations. This is the law that gives RAKSHAK its power — platforms must take grievances seriously.',
      actionText: 'SEE VIOLATION CALCULATOR',
      icon: Icons.gavel,
    ),
    _RightItem(
      section: '§22',
      title: 'Grievance Redressal',
      subtitle: 'Your right to a response in 14 days',
      description: 'You have the right to file a grievance via the IDRC (Internal Dispute Resolution Committee). The platform must respond in 14 days. If they don\'t, the case auto-escalates.',
      actionText: 'FILE A GRIEVANCE',
      icon: Icons.shield_outlined,
      highlighted: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
                children: [
                  _buildCaseLaw(),
                  const SizedBox(height: 24),
                  Text('YOUR RIGHTS', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
                  const SizedBox(height: 12),
                  ...rights.asMap().entries.map((e) {
                    final i = e.key;
                    final right = e.value;
                    return _buildRightAccordion(context, right, i);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('INDIAN GIG WORKER', style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
          Text('PROTECTION LAWS', style: GoogleFonts.bebasNeue(fontSize: 48, color: HaqTheme.accentPrimary, letterSpacing: 1.5))
              .animate().fadeIn().slideX(begin: -0.1),
          const SizedBox(height: 8),
          Text('Understanding your rights under national codes and state-specific acts (Karnataka, Rajasthan, Bihar).',
              style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, height: 1.5)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: HaqTheme.bgElevated,
            child: Text('Karnataka Platform-Based Gig Workers Act, 2025',
                style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildCaseLaw() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HaqTheme.bgElevated,
        border: const Border(left: BorderSide(color: HaqTheme.accentSecondary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events_outlined, size: 16, color: HaqTheme.accentSecondary),
              const SizedBox(width: 8),
              Text('CASE PRECEDENT', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.accentSecondary, letterSpacing: 1.5)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Khaleel M vs Zomato (Telangana HC, 2024)', style: GoogleFonts.bebasNeue(fontSize: 18, color: HaqTheme.textPrimary)),
          const SizedBox(height: 4),
          Text('High Court issued notice. Account reinstated within 7 days. Platform paid ₹18,000 in compensation.',
              style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary, height: 1.5)),
          const SizedBox(height: 12),
          Text('YOUR CASE CAN DO THE SAME.', style: GoogleFonts.bebasNeue(fontSize: 14, color: HaqTheme.accentSecondary)),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildRightAccordion(BuildContext context, _RightItem right, int index) {
    final isExpanded = _expandedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _expandedIndex = isExpanded ? -1 : index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: isExpanded
              ? (right.highlighted ? HaqTheme.accentPrimary.withOpacity(0.08) : HaqTheme.bgElevated)
              : HaqTheme.bgCard,
          border: Border.all(
            color: isExpanded
                ? (right.highlighted ? HaqTheme.accentPrimary : const Color(0xFF2A3D2C))
                : const Color(0xFF1A2A1C),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(right.icon,
                      size: 20,
                      color: isExpanded
                          ? (right.highlighted ? HaqTheme.accentPrimary : HaqTheme.textPrimary)
                          : HaqTheme.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CitationPill(section: right.section),
                            const SizedBox(width: 8),
                            if (right.highlighted)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                color: HaqTheme.accentPrimary.withOpacity(0.15),
                                child: Text('KEY', style: GoogleFonts.jetBrainsMono(fontSize: 8, color: HaqTheme.accentPrimary, letterSpacing: 1)),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(right.title, style: GoogleFonts.bebasNeue(fontSize: 20, color: isExpanded ? HaqTheme.textPrimary : HaqTheme.textSecondary)),
                        Text(right.subtitle, style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: HaqTheme.textSecondary, size: 20),
                ],
              ),
            ),
            if (isExpanded) ...[
              Container(
                width: double.infinity,
                height: 1,
                color: const Color(0xFF2A3D2C),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(right.description,
                        style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textPrimary, height: 1.6)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => context.go('/intake'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: right.highlighted ? HaqTheme.accentPrimary : HaqTheme.bgElevated,
                          foregroundColor: right.highlighted ? HaqTheme.bgPrimary : HaqTheme.accentPrimary,
                          side: right.highlighted ? null : const BorderSide(color: HaqTheme.accentPrimary),
                          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                          minimumSize: const Size(0, 44),
                        ),
                        child: Text(right.actionText, style: GoogleFonts.bebasNeue(fontSize: 16, letterSpacing: 1.5)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ).animate(delay: Duration(milliseconds: 200 + index * 80)).fadeIn().slideY(begin: 0.08),
    );
  }
}

class _RightItem {
  final String section;
  final String title;
  final String subtitle;
  final String description;
  final String actionText;
  final IconData icon;
  final bool highlighted;

  const _RightItem({
    required this.section,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.actionText,
    required this.icon,
    this.highlighted = false,
  });
}
