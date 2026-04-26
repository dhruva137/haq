import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:haq/app/theme.dart';
import 'package:haq/widgets/case_timer.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final events = [
      _TimelineEvent(
        title: 'CASE FILED',
        date: '11 Jan 2025 · 10:32 AM',
        description: 'Formal grievance sent to grievance@zomato.com with PDF attachment.',
        status: _EventStatus.completed,
        icon: Icons.send,
        referenceTag: 'EMAIL-7821',
      ),
      _TimelineEvent(
        title: 'IDRC NOTIFIED',
        date: '11 Jan 2025 · 10:32 AM',
        description: 'CC sent to Karnataka Labour Department (labour.bengaluru@kar.gov.in).',
        status: _EventStatus.completed,
        icon: Icons.mark_email_read_outlined,
      ),
      _TimelineEvent(
        title: 'AWAITING RESPONSE',
        date: 'Due: 25 Jan 2025',
        description: 'Platform must respond within 14 days per §22(4). Timer is running.',
        status: _EventStatus.active,
        icon: Icons.hourglass_top,
      ),
      _TimelineEvent(
        title: 'WELFARE BOARD ESCALATION',
        date: '26 Jan 2025',
        description: 'If no response, we auto-escalate to Karnataka Welfare Board.',
        status: _EventStatus.pending,
        icon: Icons.account_balance_outlined,
      ),
      _TimelineEvent(
        title: 'COURT FILING',
        date: 'Within 90 days',
        description: 'Final escalation under §22(10) if all prior steps fail.',
        status: _EventStatus.pending,
        icon: Icons.gavel,
      ),
    ];

    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context)),
            SliverToBoxAdapter(child: _buildTimerCard()),
            SliverToBoxAdapter(child: _buildTimelineList(events)),
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CASE', style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
          Text('TRACKER', style: GoogleFonts.bebasNeue(fontSize: 48, color: HaqTheme.accentPrimary, letterSpacing: 3))
              .animate().fadeIn().slideX(begin: -0.1),
          const SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                color: const Color(0xFF1A2A1C),
                child: Text('#RKS-2025-1042', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.textSecondary)),
              ),
              const SizedBox(width: 10),
                _statusBadge('PENDING RESPONSE'),
            ],
          ),
          const SizedBox(height: 24),
          _buildResponseButton(context),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildResponseButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => _showResponseDialog(context),
        icon: const Icon(Icons.mark_email_read, size: 20),
        label: Text('RESPONSE RECEIVED', style: GoogleFonts.bebasNeue(fontSize: 18, letterSpacing: 2)),
        style: ElevatedButton.styleFrom(
          backgroundColor: HaqTheme.accentSecondary,
          foregroundColor: HaqTheme.bgPrimary,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        ),
      ),
    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2);
  }

  void _showResponseDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: HaqTheme.bgElevated,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(4))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PLATFORM RESPONSE', style: GoogleFonts.bebasNeue(fontSize: 32, color: HaqTheme.accentSecondary)),
            Text('Did the platform respond to your grievance?', style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary)),
            const SizedBox(height: 24),
            _dialogOption(
              ctx,
              icon: Icons.check_circle_outline,
              label: 'ACCOUNT REINSTATED',
              color: HaqTheme.accentSecondary,
              onTap: () => _resolveCase(ctx, 'WIN'),
            ),
            const SizedBox(height: 12),
            _dialogOption(
              ctx,
              icon: Icons.cancel_outlined,
              label: 'GRIEVANCE REJECTED',
              color: HaqTheme.danger,
              onTap: () => _resolveCase(ctx, 'REJECTED'),
            ),
            const SizedBox(height: 12),
            _dialogOption(
              ctx,
              icon: Icons.help_outline,
              label: 'GOT A REPLY, UNSURE',
              color: HaqTheme.accentPrimary,
              onTap: () => _resolveCase(ctx, 'PENDING_REVIEW'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogOption(BuildContext context, {required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 16),
            Text(label, style: GoogleFonts.bebasNeue(fontSize: 20, color: color, letterSpacing: 1.5)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios, size: 14, color: color),
          ],
        ),
      ),
    );
  }

  void _resolveCase(BuildContext context, String type) {
    Navigator.pop(context); // Close bottom sheet
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: HaqTheme.bgElevated,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        title: Text(type == 'WIN' ? 'VICTORY' : 'CASE UPDATED', style: GoogleFonts.bebasNeue(fontSize: 36, color: HaqTheme.accentSecondary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              type == 'WIN' 
                ? 'Zomato has reinstated your account and released ₹2,400. Your rights have been upheld.' 
                : 'The platform response has been recorded. Gemini is reviewing the next steps for escalation.',
              style: GoogleFonts.dmSans(fontSize: 16, color: HaqTheme.textPrimary, height: 1.5),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  context.go('/');
                },
                style: ElevatedButton.styleFrom(backgroundColor: HaqTheme.accentSecondary),
                child: Text('DONE', style: GoogleFonts.bebasNeue(fontSize: 18, color: HaqTheme.bgPrimary)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      color: HaqTheme.accentPrimary.withOpacity(0.15),
      child: Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: HaqTheme.accentPrimary, letterSpacing: 1.5)),
    );
  }

  Widget _buildTimerCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: HaqTheme.bgElevated,
          border: const Border(left: BorderSide(color: HaqTheme.accentPrimary, width: 3)),
        ),
        child: Row(
          children: [
            CaseTimer(deadline: DateTime.now().add(const Duration(days: 9))),
            const SizedBox(width: 24),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PLATFORM MUST\nRESPOND BY', style: GoogleFonts.bebasNeue(fontSize: 20, color: HaqTheme.textPrimary, height: 1.1)),
                  const SizedBox(height: 8),
                  Text('25 January 2025', style: GoogleFonts.jetBrainsMono(fontSize: 13, color: HaqTheme.accentPrimary)),
                  const SizedBox(height: 8),
                  Text('Zomato · Account Deactivated', style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    color: const Color(0xFF0A0A00),
                    child: Text('AUTO-ESCALATION ON 26 JAN', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: HaqTheme.accentPrimary, letterSpacing: 1)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildTimelineList(List<_TimelineEvent> events) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TIMELINE', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
          const SizedBox(height: 16),
          ...events.asMap().entries.map((e) {
            final i = e.key;
            final event = e.value;
            final isLast = i == events.length - 1;
            return _TimelineEventRow(event: event, isLast: isLast, index: i);
          }),
        ],
      ),
    );
  }
}

enum _EventStatus { completed, active, pending }

class _TimelineEvent {
  final String title;
  final String date;
  final String description;
  final _EventStatus status;
  final IconData icon;
  final String? referenceTag;

  const _TimelineEvent({
    required this.title,
    required this.date,
    required this.description,
    required this.status,
    required this.icon,
    this.referenceTag,
  });
}

class _TimelineEventRow extends StatelessWidget {
  final _TimelineEvent event;
  final bool isLast;
  final int index;

  const _TimelineEventRow({required this.event, required this.isLast, required this.index});

  @override
  Widget build(BuildContext context) {
    final Color dotColor;
    final Color lineColor;

    switch (event.status) {
      case _EventStatus.completed:
        dotColor = HaqTheme.accentSecondary;
        lineColor = HaqTheme.accentSecondary.withOpacity(0.3);
        break;
      case _EventStatus.active:
        dotColor = HaqTheme.accentPrimary;
        lineColor = HaqTheme.accentPrimary.withOpacity(0.3);
        break;
      case _EventStatus.pending:
        dotColor = const Color(0xFF2A3D2C);
        lineColor = const Color(0xFF1A2A1C);
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Left: dot + line
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: event.status == _EventStatus.completed
                        ? dotColor
                        : dotColor.withOpacity(0.15),
                    border: Border.all(color: dotColor, width: 2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(event.icon, size: 14, color: event.status == _EventStatus.completed ? HaqTheme.bgPrimary : dotColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: lineColor,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Right: content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: GoogleFonts.bebasNeue(
                        fontSize: 18,
                        color: event.status == _EventStatus.pending ? HaqTheme.textSecondary : HaqTheme.textPrimary,
                        letterSpacing: 1.2,
                      )),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(event.date, style: GoogleFonts.jetBrainsMono(fontSize: 10, color: dotColor)),
                      if (event.referenceTag != null) ...[
                        const SizedBox(width: 8),
                        Text('· ${event.referenceTag}', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.textSecondary)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(event.description,
                      style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary, height: 1.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate(delay: Duration(milliseconds: 200 + index * 120)).fadeIn().slideX(begin: 0.1);
  }
}
