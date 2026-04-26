import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haq/app/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  String _selectedLanguage = 'kn';
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarBrightness: Brightness.dark,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentPage = i),
            children: [_buildPage1(), _buildPage2(), _buildPage3()],
          ),
          Positioned(
            bottom: 32,
            left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: _currentPage == i ? 24 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: _currentPage == i ? HaqTheme.accentPrimary : HaqTheme.bgCard,
                  borderRadius: BorderRadius.circular(4),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage1() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1A0C), Color(0xFF0C1A0E), Color(0xFF091508)],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(32, 80, 32, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: HaqTheme.accentPrimary.withOpacity(0.6)),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'INDIA · PHASE 1 PILOT',
              style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.accentPrimary, letterSpacing: 2),
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 24),
          // Logo
          Text('HAQ',
            style: GoogleFonts.bebasNeue(
              fontSize: 88,
              color: HaqTheme.accentPrimary,
              height: 0.9,
              letterSpacing: 4,
            ),
          ).animate().fadeIn(delay: 400.ms).slideX(begin: -0.2),
          Text('Aapka haq. Aapki bhasha. Aapki taraf.',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              color: HaqTheme.textSecondary,
              letterSpacing: 1.2,
            ),
          ).animate().fadeIn(delay: 600.ms),
          const SizedBox(height: 32),
          Container(width: 48, height: 3, color: HaqTheme.accentPrimary)
              .animate().fadeIn(delay: 700.ms).scaleX(begin: 0),
          const SizedBox(height: 24),
          Text(
            'Your rights.\nYour language.\nYour side.',
            style: GoogleFonts.dmSans(fontSize: 28, height: 1.3, color: HaqTheme.textPrimary),
          ).animate().fadeIn(delay: 800.ms).slideY(begin: 0.2),
          const SizedBox(height: 16),
          Text(
            'AI-powered legal protection for every gig worker in India. Built on national social security codes and state laws.',
            style: GoogleFonts.dmSans(fontSize: 15, color: HaqTheme.textSecondary, height: 1.6),
          ).animate().fadeIn(delay: 1000.ms),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => _controller.nextPage(duration: 400.ms, curve: Curves.easeInOut),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('GET STARTED', style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 2)),
                  const SizedBox(width: 12),
                  const Icon(Icons.arrow_forward, size: 20),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 1200.ms).slideY(begin: 0.3),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildPage2() {
    final langs = [
      ('ಕನ್ನಡ', 'Kannada', 'kn', '🇮🇳'),
      ('हिंदी', 'Hindi', 'hi', '🇮🇳'),
      ('தமிழ்', 'Tamil', 'ta', '🇮🇳'),
      ('తెలుగు', 'Telugu', 'te', '🇮🇳'),
      ('বাংলা', 'Bengali', 'bn', '🇮🇳'),
      ('मराठी', 'Marathi', 'mr', '🇮🇳'),
    ];
    return Container(
      color: HaqTheme.bgPrimary,
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CHOOSE YOUR', style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, letterSpacing: 2)),
          Text('LANGUAGE', style: GoogleFonts.bebasNeue(fontSize: 52, color: HaqTheme.accentPrimary)),
          const SizedBox(height: 8),
          Text('The app will guide you entirely in the language you pick.',
              style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary)),
          const SizedBox(height: 32),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: langs.asMap().entries.map((e) {
                final i = e.key;
                final lang = e.value;
                final isSelected = _selectedLanguage == lang.$3;
                return GestureDetector(
                  onTap: () => setState(() => _selectedLanguage = lang.$3),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: isSelected ? HaqTheme.accentPrimary.withOpacity(0.12) : HaqTheme.bgElevated,
                      border: Border.all(
                        color: isSelected ? HaqTheme.accentPrimary : const Color(0xFF2A3D2C),
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(lang.$1, style: TextStyle(fontSize: 36, color: isSelected ? HaqTheme.accentPrimary : HaqTheme.textPrimary)),
                        const SizedBox(height: 6),
                        Text(lang.$2, style: GoogleFonts.dmSans(fontSize: 13, color: isSelected ? HaqTheme.accentPrimary : HaqTheme.textSecondary, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal)),
                        if (isSelected) ...[
                          const SizedBox(height: 4),
                          Container(width: 20, height: 2, color: HaqTheme.accentPrimary),
                        ],
                      ],
                    ),
                  ).animate(delay: Duration(milliseconds: i * 100)).fadeIn().scale(begin: const Offset(0.92, 0.92)),
                );
              }).toList(),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => _controller.nextPage(duration: 400.ms, curve: Curves.easeInOut),
              child: Text('CONTINUE IN ${_selectedLangName}', style: GoogleFonts.bebasNeue(fontSize: 20)),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  String get _selectedLangName {
    const map = {'kn': 'KANNADA', 'hi': 'HINDI', 'ta': 'TAMIL', 'te': 'TELUGU'};
    return map[_selectedLanguage] ?? 'KANNADA';
  }

  Widget _buildPage3() {
    final steps = [
      (Icons.mic, 'ಮಾತನಾಡಿ / Speak', 'Tell us what happened in Kannada, Hindi, or any language you speak.'),
      (Icons.auto_awesome, 'AI Analyses', 'Our AI reads the Karnataka Act and finds exactly which law was broken.'),
      (Icons.gavel, 'File in 1 tap', 'Formal grievance filed directly to the platform\'s IDRC team.'),
      (Icons.timer_outlined, '14-Day Clock', 'Platform must respond in 14 days by law. We track it for you.'),
    ];
    return Container(
      color: HaqTheme.bgPrimary,
      padding: const EdgeInsets.fromLTRB(24, 80, 24, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HOW IT', style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, letterSpacing: 2)),
          Text('WORKS', style: GoogleFonts.bebasNeue(fontSize: 52, color: HaqTheme.accentPrimary)),
          const SizedBox(height: 32),
          ...steps.asMap().entries.map((e) {
            final i = e.key;
            final step = e.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: HaqTheme.accentPrimary.withOpacity(0.12),
                      border: Border.all(color: HaqTheme.accentPrimary.withOpacity(0.4)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Icon(step.$1, color: HaqTheme.accentPrimary, size: 22),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(step.$2, style: GoogleFonts.bebasNeue(fontSize: 20, color: HaqTheme.textPrimary)),
                        const SizedBox(height: 2),
                        Text(step.$3, style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, height: 1.5)),
                      ],
                    ),
                  ),
                ],
              ).animate(delay: Duration(milliseconds: 200 + i * 150)).fadeIn().slideX(begin: 0.2),
            );
          }),
          const Spacer(),
          // Legal Disclaimer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: HaqTheme.danger.withOpacity(0.05),
              border: Border.all(color: HaqTheme.danger.withOpacity(0.2)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(Icons.gavel_outlined, size: 14, color: HaqTheme.danger),
                  const SizedBox(width: 8),
                  Text('LEGAL DISCLAIMER', style: GoogleFonts.bebasNeue(fontSize: 14, color: HaqTheme.danger, letterSpacing: 1)),
                ]),
                const SizedBox(height: 8),
                Text(
                  'HAQ provides AI-drafted assistance. This is not formal legal advice. All drafts are reviewed by our legal cell before filing to ensure accuracy.',
                  style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary, height: 1.4),
                ),
              ],
            ),
          ).animate(delay: 1100.ms).fadeIn(),
          const SizedBox(height: 16),
          // SDG badge
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HaqTheme.bgElevated,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: const Color(0xFF2A3D2C)),
            ),
            child: Row(
              children: [
                const Text('🛡️', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                Expanded(child: Text('Your data is encrypted. Voice and documents are used only for case analysis.',
                    style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary))),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => context.go('/'),
              child: Text('BEGIN MY CASE', style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 2)),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
