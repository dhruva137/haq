import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:haq/app/theme.dart';

class VoiceIntakeScreen extends StatefulWidget {
  const VoiceIntakeScreen({super.key});

  @override
  State<VoiceIntakeScreen> createState() => _VoiceIntakeScreenState();
}

class _VoiceIntakeScreenState extends State<VoiceIntakeScreen>
    with SingleTickerProviderStateMixin {
  // ── State ──
  _VoiceState _state = _VoiceState.idle;
  String _selectedPlatform = 'Zomato';
  double _seconds = 0;
  final List<_TranscriptLine> _lines = [];
  final List<double> _bars = List.generate(40, (_) => 0.05);

  Timer? _clock;
  Timer? _wave;
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _clock?.cancel();
    _wave?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  // ── Actions ──
  void _start() {
    HapticFeedback.mediumImpact();
    setState(() {
      _state = _VoiceState.recording;
      _seconds = 0;
      _lines.clear();
    });
    _pulse.repeat(reverse: true);

    _wave = Timer.periodic(const Duration(milliseconds: 70), (_) {
      if (_state != _VoiceState.recording) return;
      setState(() {
        _bars.removeAt(0);
        _bars.add(0.1 + Random().nextDouble() * 0.9);
      });
    });

    _clock = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_state != _VoiceState.recording) return;
      setState(() => _seconds += 0.1);

      // Simulated live transcript
      if (_seconds > 1.8 && _lines.isEmpty) {
        _addLine('ನನ್ನ account ನಿನ್ನೆ deactivate ಮಾಡಿದ್ದಾರೆ...', 'My account was deactivated yesterday...');
      }
      if (_seconds > 4.5 && _lines.length == 1) {
        _addLine('Zomato ಯಾವುದೇ notice ಕೊಡಲಿಲ್ಲ, suddenly ಮಾಡಿದ್ದಾರೆ', 'Zomato gave no notice, did it suddenly');
      }
      if (_seconds > 7.0 && _lines.length == 2) {
        _addLine('₹2,400 ಬಾಕಿ ಇದೆ ಅವರು ಕೊಡ್ತಿಲ್ಲ', '₹2,400 is pending, they won\'t pay');
      }
    });
  }

  void _stop() {
    HapticFeedback.heavyImpact();
    _clock?.cancel();
    _wave?.cancel();
    _pulse.stop();
    _pulse.reset();

    setState(() {
      _state = _VoiceState.processing;
      for (int i = 0; i < _bars.length; i++) {
        _bars[i] = 0.05;
      }
    });

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      HapticFeedback.heavyImpact();
      setState(() => _state = _VoiceState.done);
    });
  }

  void _addLine(String native, String en) {
    HapticFeedback.lightImpact();
    setState(() => _lines.add(_TranscriptLine(native, en)));
  }

  String get _time {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds.toInt() % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // ── Build ──
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HaqTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(),
            const SizedBox(height: 8),
            _platforms(),
            const SizedBox(height: 20),
            Expanded(child: _body()),
            _bottom(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _topBar() {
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
          if (_state == _VoiceState.recording) ...[
            Container(
              width: 8, height: 8,
              decoration: const BoxDecoration(color: HaqTheme.danger, shape: BoxShape.circle),
            ).animate(onPlay: (c) => c.repeat(reverse: true))
             .fade(begin: 1, end: 0.3, duration: 600.ms),
            const SizedBox(width: 8),
            Text('REC $_time', style: GoogleFonts.jetBrainsMono(fontSize: 12, color: HaqTheme.danger)),
          ],
        ],
      ),
    );
  }

  Widget _platforms() {
    final list = ['Zomato', 'Swiggy', 'Uber', 'Ola', 'Other'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('WHICH PLATFORM?', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: list.map((p) {
                final sel = p == _selectedPlatform;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPlatform = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? HaqTheme.accentPrimary.withOpacity(0.15) : HaqTheme.bgElevated,
                        border: Border.all(color: sel ? HaqTheme.accentPrimary : const Color(0xFF2A3D2C), width: sel ? 2 : 1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(p, style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: sel ? HaqTheme.accentPrimary : HaqTheme.textSecondary,
                        fontWeight: sel ? FontWeight.w600 : FontWeight.normal,
                      )),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _body() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _waveform(),
          const SizedBox(height: 16),
          _statusLabel(),
          const SizedBox(height: 20),
          _transcript(),
          if (_state == _VoiceState.done) ...[
            const SizedBox(height: 16),
            _aiCard(),
          ],
        ],
      ),
    );
  }

  Widget _waveform() {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: HaqTheme.bgElevated,
        border: Border.all(color: _state == _VoiceState.recording ? HaqTheme.accentPrimary.withOpacity(0.4) : const Color(0xFF2A3D2C)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: CustomPaint(
        size: const Size(double.infinity, 84),
        painter: _WavePainter(
          bars: _bars,
          color: _state == _VoiceState.recording
              ? HaqTheme.accentPrimary
              : (_state == _VoiceState.processing ? HaqTheme.accentSecondary : HaqTheme.textSecondary),
          active: _state == _VoiceState.recording,
        ),
      ),
    );
  }

  Widget _statusLabel() {
    final (String text, Color color, IconData icon) = switch (_state) {
      _VoiceState.idle => ('TAP THE MIC TO START', HaqTheme.textSecondary, Icons.mic),
      _VoiceState.recording => ('LISTENING · SPEAK IN YOUR LANGUAGE', HaqTheme.accentPrimary, Icons.hearing),
      _VoiceState.processing => ('AI IS READING THE LAW...', HaqTheme.accentSecondary, Icons.auto_awesome),
      _VoiceState.done => ('ANALYSIS COMPLETE', HaqTheme.accentSecondary, Icons.check_circle),
    };

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(text, style: GoogleFonts.bebasNeue(fontSize: 14, color: color, letterSpacing: 1.5)),
      ],
    );
  }

  Widget _transcript() {
    if (_lines.isEmpty && _state == _VoiceState.idle) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: HaqTheme.bgElevated,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: const Color(0xFF2A3D2C)),
        ),
        child: Column(children: [
          const Icon(Icons.mic_none, size: 40, color: HaqTheme.textSecondary),
          const SizedBox(height: 12),
          Text('Speak in Kannada, Hindi, Tamil, Telugu, or English.\nThe AI understands code-switching (e.g. Kanglish).',
              style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, height: 1.6), textAlign: TextAlign.center),
        ]),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_lines.isNotEmpty)
          Text('LIVE TRANSCRIPT', style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2)),
        const SizedBox(height: 8),
        ..._lines.map((l) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: HaqTheme.bgElevated,
            border: Border(left: BorderSide(color: HaqTheme.accentPrimary, width: 2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.native, style: GoogleFonts.dmSans(fontSize: 17, color: HaqTheme.textPrimary, height: 1.4)),
              const SizedBox(height: 4),
              Text(l.en, style: GoogleFonts.dmSans(fontSize: 13, color: HaqTheme.textSecondary, fontStyle: FontStyle.italic)),
            ],
          ),
        ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.08)),
      ],
    );
  }

  Widget _aiCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: HaqTheme.accentSecondary.withOpacity(0.08),
        border: Border.all(color: HaqTheme.accentSecondary.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.auto_awesome, size: 16, color: HaqTheme.accentSecondary),
            const SizedBox(width: 8),
            Text('AI EXTRACTION', style: GoogleFonts.bebasNeue(fontSize: 14, color: HaqTheme.accentSecondary, letterSpacing: 1.5)),
          ]),
          const SizedBox(height: 12),
          _row('TYPE', 'Account Deactivation'),
          _row('PLATFORM', _selectedPlatform),
          _row('NOTICE GIVEN', 'No'),
          _row('AMOUNT DUE', '₹2,400'),
          _row('LAW VIOLATED', '§16 — Deactivation Notice'),
          _row('CONFIDENCE', '94%'),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1);
  }

  Widget _row(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        SizedBox(width: 110, child: Text(k, style: GoogleFonts.jetBrainsMono(fontSize: 10, color: HaqTheme.textSecondary, letterSpacing: 1))),
        Expanded(child: Text(v, style: GoogleFonts.dmSans(fontSize: 14, color: HaqTheme.textPrimary, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _bottom() {
    if (_state == _VoiceState.processing) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          width: double.infinity,
          height: 52,
          decoration: BoxDecoration(color: HaqTheme.bgElevated, borderRadius: BorderRadius.circular(4)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: HaqTheme.accentSecondary)),
              const SizedBox(width: 12),
              Text('ANALYSING WITH GEMINI...', style: GoogleFonts.bebasNeue(fontSize: 16, color: HaqTheme.accentSecondary, letterSpacing: 1.5)),
            ],
          ),
        ),
      );
    }

    if (_state == _VoiceState.done) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: () => context.push('/grievance-review'),
              style: ElevatedButton.styleFrom(backgroundColor: HaqTheme.accentPrimary, shape: const RoundedRectangleBorder()),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('PREPARE MY GRIEVANCE', style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 2, color: HaqTheme.bgPrimary)),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward, size: 20, color: HaqTheme.bgPrimary),
                ],
              ),
            ),
          ).animate().fadeIn().slideY(begin: 0.2),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => setState(() { _state = _VoiceState.idle; _lines.clear(); }),
            child: Text('Record again', style: GoogleFonts.dmSans(color: HaqTheme.textSecondary)),
          ),
        ]),
      );
    }

    // Idle / Recording
    return Column(children: [
      GestureDetector(
        onTap: _state == _VoiceState.recording ? _stop : _start,
        child: _PulseButton(
          animation: _pulse,
          isRecording: _state == _VoiceState.recording,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _state == _VoiceState.recording ? 'TAP TO STOP' : 'TAP TO SPEAK',
        style: GoogleFonts.bebasNeue(fontSize: 13, color: HaqTheme.textSecondary, letterSpacing: 2),
      ),
    ]);
  }
}

// ── Helpers ──
enum _VoiceState { idle, recording, processing, done }

class _TranscriptLine {
  final String native;
  final String en;
  const _TranscriptLine(this.native, this.en);
}

class _WavePainter extends CustomPainter {
  final List<double> bars;
  final Color color;
  final bool active;
  _WavePainter({required this.bars, required this.color, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / bars.length;
    final cy = size.height / 2;
    final maxH = size.height * 0.42;

    // Center line
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), Paint()..color = color.withOpacity(0.08)..strokeWidth = 1);

    for (int i = 0; i < bars.length; i++) {
      final a = active ? bars[i] : 0.05;
      final h = a * maxH;
      final x = i * w + w / 2;
      final dist = (i - bars.length / 2).abs() / (bars.length / 2);
      final opacity = 0.35 + (1 - dist) * 0.65;

      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, cy), width: w * 0.55, height: h * 2),
        const Radius.circular(2),
      );
      canvas.drawRRect(rect, Paint()..color = color.withOpacity(opacity));

      // Glow on loud bars
      if (a > 0.6 && active) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, cy), width: w * 0.75, height: h * 2.3),
            const Radius.circular(3),
          ),
          Paint()..color = color.withOpacity(0.12),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => true;
}

class _PulseButton extends AnimatedWidget {
  final bool isRecording;

  const _PulseButton({
    required Animation<double> animation,
    required this.isRecording,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final Animation<double> anim = listenable as Animation<double>;
    final s = isRecording ? 1.0 + anim.value * 0.1 : 1.0;
    final baseColor = isRecording ? HaqTheme.danger : HaqTheme.accentPrimary;

    return Transform.scale(
      scale: s,
      child: Container(
        height: 80, width: 80,
        decoration: BoxDecoration(
          color: baseColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: baseColor.withOpacity(0.35),
              blurRadius: isRecording ? 24 + anim.value * 12 : 12,
              spreadRadius: isRecording ? 4 + anim.value * 6 : 2,
            ),
          ],
        ),
        child: Icon(
          isRecording ? Icons.stop_rounded : Icons.mic,
          size: 36, color: HaqTheme.bgPrimary,
        ),
      ),
    );
  }
}
