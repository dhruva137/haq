import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:haq/app/theme.dart';

class ContractExplainerScreen extends StatefulWidget {
  const ContractExplainerScreen({super.key});

  @override
  State<ContractExplainerScreen> createState() => _ContractExplainerScreenState();
}

class _ContractExplainerScreenState extends State<ContractExplainerScreen> {
  _ExplainerState _state = _ExplainerState.idle;
  Uint8List? _imageBytes;
  String _docType = '';
  String _riskLevel = '';
  List<String> _bullets = [];
  String _selectedLang = 'kn';

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, maxWidth: 1200, imageQuality: 85);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _state = _ExplainerState.analysing;
    });

    // Simulate Gemini analysis (in production, call backend /api/v1/contract/explain)
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;
    setState(() {
      _state = _ExplainerState.done;
      _docType = 'Deactivation Notice';
      _riskLevel = 'high';
      _bullets = _selectedLang == 'kn'
          ? [
              'ನಿಮ್ಮ ಖಾತೆಯನ್ನು 14 ದಿನಗಳ ಒಳಗೆ ಸ್ಥಗಿತಗೊಳಿಸಲಾಗುವುದು ಎಂದು ಈ ನೋಟಿಸ್ ಹೇಳುತ್ತಿದೆ.',
              '§16 ಪ್ರಕಾರ ಅವರು 14 ದಿನಗಳ ಮುಂಚೆ ಲಿಖಿತ ನೋಟಿಸ್ ಕೊಡಬೇಕಿತ್ತು — ಆದರೆ ಕೊಟ್ಟಿಲ್ಲ.',
              'ನೀವು RAKSHAK ಮೂಲಕ ದೂರು ಸಲ್ಲಿಸಬಹುದು. ಅವರು 14 ದಿನಗಳಲ್ಲಿ ಉತ್ತರ ಕೊಡಬೇಕು.',
            ]
          : _selectedLang == 'hi'
              ? [
                  'यह नोटिस कहता है कि आपका अकाउंट 14 दिनों में बंद कर दिया जाएगा.',
                  '§16 के तहत उन्हें 14 दिन पहले लिखित नोटिस देना चाहिए था — लेकिन नहीं दिया.',
                  'आप RAKSHAK के जरिए शिकायत दर्ज कर सकते हैं. उन्हें 14 दिनों में जवाब देना होगा.',
                ]
              : [
                  'This notice says your account will be deactivated within 14 days.',
                  'Under §16, they should have given you 14 days written notice first — they didn\'t.',
                  'You can file a grievance through RAKSHAK. They must respond in 14 days.',
                ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                child: _buildContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Row(children: [
              const Icon(Icons.arrow_back_ios, size: 14, color: HaqTheme.textSecondary),
              Text('BACK', style: GoogleFonts.jetBrainsMono(fontSize: 11, color: HaqTheme.textSecondary, letterSpacing: 1.5)),
            ]),
          ),
          const Spacer(),
          _langSelector(),
        ],
      ),
    );
  }

  Widget _langSelector() {
    return Row(
      children: ['kn', 'hi', 'en'].map((l) {
        final sel = l == _selectedLang;
        final label = l == 'kn' ? 'ಕನ್ನಡ' : (l == 'hi' ? 'हिंदी' : 'EN');
        return Padding(
          padding: const EdgeInsets.only(left: 6),
          child: GestureDetector(
            onTap: () => setState(() => _selectedLang = l),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: sel ? HaqTheme.accentPrimary.withOpacity(0.15) : Colors.transparent,
                border: Border.all(color: sel ? HaqTheme.accentPrimary : const Color(0xFF2A3D2C)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(label, style: GoogleFonts.dmSans(fontSize: 12, color: sel ? HaqTheme.accentPrimary : HaqTheme.textSecondary)),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildContent() {
    switch (_state) {
      case _ExplainerState.idle:
        return _buildIdleView();
      case _ExplainerState.analysing:
        return _buildAnalysingView();
      case _ExplainerState.done:
        return _buildResultView();
    }
  }

  Widget _buildIdleView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text('CONTRACT', style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
        Text('EXPLAINER', style: GoogleFonts.bebasNeue(fontSize: 52, color: HaqTheme.accentPrimary, letterSpacing: 3))
            .animate().fadeIn().slideX(begin: -0.1),
        const SizedBox(height: 8),
        Text('Photograph any platform document. AI will explain it in your language.',
            style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textSecondary, height: 1.5)),
        const SizedBox(height: 32),

        // Camera option
        _actionCard(
          icon: Icons.camera_alt_outlined,
          title: 'TAKE PHOTO',
          subtitle: 'Use your camera to capture the document',
          color: HaqTheme.accentPrimary,
          onTap: () => _pickImage(ImageSource.camera),
        ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 12),

        // Gallery option
        _actionCard(
          icon: Icons.photo_library_outlined,
          title: 'FROM GALLERY',
          subtitle: 'Pick a screenshot or saved document',
          color: HaqTheme.accentSecondary,
          onTap: () => _pickImage(ImageSource.gallery),
        ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.1),
        const SizedBox(height: 32),

        // Examples
        Text('WHAT CAN YOU SCAN?', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
        const SizedBox(height: 12),
        _exampleChip('📄', 'Platform contracts & terms'),
        _exampleChip('📧', 'Deactivation emails or notices'),
        _exampleChip('💰', 'Payment summaries & deductions'),
        _exampleChip('📋', 'Policy updates from the platform'),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: HaqTheme.bgElevated,
            border: Border.all(color: const Color(0xFF2A3D2C)),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(children: [
            const Icon(Icons.lock_outline, size: 14, color: HaqTheme.textSecondary),
            const SizedBox(width: 10),
            Expanded(child: Text('Your photo is analysed by AI and never stored.',
                style: GoogleFonts.dmSans(fontSize: 11, color: HaqTheme.textSecondary))),
          ]),
        ),
      ],
    );
  }

  Widget _actionCard({required IconData icon, required String title, required String subtitle, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: HaqTheme.bgElevated,
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: color.withOpacity(0.3)),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.bebasNeue(fontSize: 22, color: HaqTheme.textPrimary, letterSpacing: 1.5)),
              Text(subtitle, style: GoogleFonts.dmSans(fontSize: 12, color: HaqTheme.textSecondary)),
            ],
          )),
          Icon(Icons.arrow_forward_ios, size: 14, color: color),
        ]),
      ),
    );
  }

  Widget _exampleChip(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Text(text, style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary)),
      ]),
    );
  }

  Widget _buildAnalysingView() {
    return Column(
      children: [
        const SizedBox(height: 40),
        if (_imageBytes != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: HaqTheme.accentPrimary.withOpacity(0.3)),
              ),
              child: Image.memory(_imageBytes!, fit: BoxFit.cover),
            ),
          ).animate(onPlay: (c) => c.repeat(reverse: true))
           .shimmer(duration: 1.5.seconds, color: HaqTheme.accentPrimary.withOpacity(0.15)),
          const SizedBox(height: 24),
        ],
        const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: HaqTheme.accentSecondary)),
        const SizedBox(height: 16),
        Text('READING DOCUMENT...', style: GoogleFonts.bebasNeue(fontSize: 18, color: HaqTheme.accentSecondary, letterSpacing: 2)),
        const SizedBox(height: 8),
        Text('Gemini is extracting key information', style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary)),
      ],
    );
  }

  Widget _buildResultView() {
    final riskColor = _riskLevel == 'high' ? HaqTheme.danger : (_riskLevel == 'medium' ? HaqTheme.accentPrimary : HaqTheme.accentSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        // Image preview
        if (_imageBytes != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(height: 140, width: double.infinity, child: Image.memory(_imageBytes!, fit: BoxFit.cover)),
          ),
        const SizedBox(height: 16),

        // Doc type + risk
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            color: HaqTheme.bgElevated,
            child: Text(_docType.toUpperCase(), style: GoogleFonts.bebasNeue(fontSize: 16, color: HaqTheme.textPrimary)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            color: riskColor.withOpacity(0.15),
            child: Row(children: [
              Icon(Icons.warning_amber, size: 12, color: riskColor),
              const SizedBox(width: 4),
              Text(_riskLevel.toUpperCase(), style: GoogleFonts.jetBrainsMono(fontSize: 9, color: riskColor, letterSpacing: 1.5)),
            ]),
          ),
        ]).animate().fadeIn(),
        const SizedBox(height: 20),

        // Header
        Text('IN PLAIN WORDS', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
        const SizedBox(height: 12),

        // Bullets
        ...List.generate(_bullets.length, (i) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: HaqTheme.bgElevated,
              border: Border(left: BorderSide(color: i == 1 ? riskColor : HaqTheme.accentPrimary, width: 3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(
                    color: HaqTheme.accentPrimary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(child: Text('${i + 1}', style: GoogleFonts.bebasNeue(fontSize: 14, color: HaqTheme.accentPrimary))),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(_bullets[i], style: GoogleFonts.dmSans(fontSize: 15, color: HaqTheme.textPrimary, height: 1.5))),
              ],
            ),
          ).animate(delay: Duration(milliseconds: 200 + i * 150)).fadeIn().slideX(begin: 0.1);
        }),
        const SizedBox(height: 20),

        // Action buttons
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () => context.go('/intake'),
            style: ElevatedButton.styleFrom(backgroundColor: HaqTheme.accentPrimary, shape: const RoundedRectangleBorder()),
            child: Text('FILE A GRIEVANCE ABOUT THIS', style: GoogleFonts.bebasNeue(fontSize: 18, letterSpacing: 1.5, color: HaqTheme.bgPrimary)),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: () => setState(() { _state = _ExplainerState.idle; _imageBytes = null; }),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF2A3D2C)),
              shape: const RoundedRectangleBorder(),
            ),
            child: Text('SCAN ANOTHER DOCUMENT', style: GoogleFonts.bebasNeue(fontSize: 14, color: HaqTheme.textSecondary, letterSpacing: 1.5)),
          ),
        ),
      ],
    );
  }
}

enum _ExplainerState { idle, analysing, done }
