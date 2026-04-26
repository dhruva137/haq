import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haq/app/theme.dart';
import 'package:haq/widgets/case_timer.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context)),
          SliverToBoxAdapter(child: _buildActiveCaseCard(context)),
          SliverToBoxAdapter(child: _buildShadowWatchBanner()),
          SliverToBoxAdapter(child: _buildQuickActions(context)),
          SliverToBoxAdapter(child: _buildStatsRow()),
          SliverToBoxAdapter(child: _buildRightsReminder()),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('HAQ', style: GoogleFonts.bebasNeue(fontSize: 36, color: HaqTheme.accentPrimary, letterSpacing: 3)),
              Text('ಹಕ್ · हक · HAQ', style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary)),
            ],
          ),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: HaqTheme.accentSecondary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: HaqTheme.accentSecondary.withOpacity(0.4)),
                ),
                child: Text('ACTIVE', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: HaqTheme.accentSecondary, letterSpacing: 1.5)),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: HaqTheme.textSecondary, size: 22),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildActiveCaseCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: HaqTheme.bgElevated,
          border: const Border(left: BorderSide(color: HaqTheme.accentPrimary, width: 3)),
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(4),
            bottomRight: Radius.circular(4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF2A3D2C))),
              ),
              child: Row(
                children: [
                  Text('ACTIVE CASE', style: GoogleFonts.bebasNeue(fontSize: 14, color: HaqTheme.accentPrimary, letterSpacing: 2)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    color: const Color(0xFF1A2A1C),
                    child: Text('#RKS-2025-1042', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: HaqTheme.textSecondary)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Timer
                  CaseTimer(deadline: DateTime.now().add(const Duration(days: 9))),
                  const SizedBox(width: 24),
                  // Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _platformBadge('ZOMATO'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Account Deactivated', style: GoogleFonts.bebasNeue(fontSize: 22, color: HaqTheme.textPrimary)),
                        const SizedBox(height: 4),
                        Text('Without 14-day notice (§16)', style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => context.go('/timeline'),
                          child: Row(
                            children: [
                              Text('VIEW TIMELINE', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.accentPrimary)),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward, size: 14, color: HaqTheme.accentPrimary),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Status bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: const Color(0xFF0F1F12),
              child: Row(
                children: [
                  const Icon(Icons.hourglass_top, size: 12, color: HaqTheme.accentPrimary),
                  const SizedBox(width: 6),
                  Text('Platform must respond by 25 Jan 2025', style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _platformBadge(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      color: const Color(0xFFE84040).withOpacity(0.15),
      child: Text(name, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: const Color(0xFFFF6060), letterSpacing: 1.5)),
    );
  }

  Widget _buildShadowWatchBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: HaqTheme.bgCard,
          border: Border.all(color: const Color(0xFF2A3D2C)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Container(
              width: 8, height: 8,
              decoration: const BoxDecoration(color: HaqTheme.accentSecondary, shape: BoxShape.circle),
            ).animate(onPlay: (c) => c.repeat())
             .scale(begin: const Offset(1, 1), end: const Offset(1.4, 1.4), duration: 1.2.seconds)
             .then().scale(begin: const Offset(1.4, 1.4), end: const Offset(1, 1), duration: 1.2.seconds),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('SHADOW WATCH ACTIVE', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.accentSecondary, letterSpacing: 1.5)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: HaqTheme.accentSecondary.withOpacity(0.12),
                          border: Border.all(color: HaqTheme.accentSecondary.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text('BETA', style: GoogleFonts.jetBrainsMono(fontSize: 7, color: HaqTheme.accentSecondary, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  Text('Monitoring acceptance rate & order patterns', style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.shield_outlined, color: HaqTheme.accentSecondary, size: 18),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () => context.go('/intake'),
                icon: const Icon(Icons.add, size: 18),
                label: Text('NEW CASE', style: GoogleFonts.bebasNeue(fontSize: 20, letterSpacing: 1.5)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: HaqTheme.accentPrimary,
                  foregroundColor: HaqTheme.bgPrimary,
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: () => context.go('/rights'),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF2A3D2C)),
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                  foregroundColor: HaqTheme.textSecondary,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.menu_book_outlined, size: 16),
                    const SizedBox(height: 2),
                    Text('MY RIGHTS', style: GoogleFonts.bebasNeue(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Row(
        children: [
          _statBox('1', 'ACTIVE CASE'),
          const SizedBox(width: 10),
          _statBox('0', 'RESOLVED'),
          const SizedBox(width: 10),
          _statBox('₹2.4K', 'PENDING'),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms);
  }

  Widget _statBox(String val, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: HaqTheme.bgElevated,
          border: Border.all(color: const Color(0xFF2A3D2C)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          children: [
            Text(val, style: GoogleFonts.bebasNeue(fontSize: 24, color: HaqTheme.accentPrimary)),
            Text(label, style: GoogleFonts.dmSans(fontSize: 9, color: HaqTheme.textSecondary, letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }

  Widget _buildRightsReminder() {
    final tips = [
      ('§16', 'Platforms must give 14 days written notice before deactivating your account.'),
      ('§15', 'Platforms cannot deduct pay without a valid reason and notice.'),
      ('§22', 'You have the right to file a grievance, and they must respond in 14 days.'),
    ];
    final tip = tips[DateTime.now().day % tips.length];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TODAY\'S RIGHT', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: HaqTheme.bgElevated,
              border: Border(left: BorderSide(color: HaqTheme.accentPrimary, width: 3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: HaqTheme.accentPrimary.withOpacity(0.15),
                  child: Text(tip.$1, style: GoogleFonts.jetBrainsMono(fontSize: 11, color: HaqTheme.accentPrimary)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(tip.$2, style: GoogleFonts.dmSans(fontSize: 14, height: 1.5)),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 700.ms);
  }
}
