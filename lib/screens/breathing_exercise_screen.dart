import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BreathingExerciseScreen extends StatefulWidget {
  const BreathingExerciseScreen({super.key});

  @override
  State<BreathingExerciseScreen> createState() =>
      _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen>
    with TickerProviderStateMixin {
  late AnimationController _breathController;
  late Animation<double> _breathAnim;

  final _exercises = [
    _BreathExercise(
      name: '4-7-8 Breathing',
      description: 'Inhale 4s • Hold 7s • Exhale 8s',
      color: const Color(0xFF26A69A),
      inhale: 4,
      hold: 7,
      exhale: 8,
      icon: Icons.air_outlined,
      benefit: 'Best for: Anxiety & sleep',
    ),
    _BreathExercise(
      name: 'Box Breathing',
      description: 'Inhale 4s • Hold 4s • Exhale 4s • Hold 4s',
      color: const Color(0xFF5C6BC0),
      inhale: 4,
      hold: 4,
      exhale: 4,
      icon: Icons.crop_square_rounded,
      benefit: 'Best for: Stress & focus',
    ),
    _BreathExercise(
      name: 'Deep Belly Breathing',
      description: 'Inhale 5s • Hold 2s • Exhale 5s',
      color: const Color(0xFF29B6F6),
      inhale: 5,
      hold: 2,
      exhale: 5,
      icon: Icons.favorite_outline_rounded,
      benefit: 'Best for: Relaxation',
    ),
  ];

  int _selectedExercise = 0;
  bool _isRunning = false;
  String _phase = 'Ready';
  int _countdown = 0;
  int _cycleCount = 0;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(vsync: this);
    _breathAnim = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _breathController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  Future<void> _startBreathing() async {
    setState(() {
      _isRunning = true;
      _cycleCount = 0;
    });

    final ex = _exercises[_selectedExercise];

    for (int cycle = 0; cycle < 4 && _isRunning; cycle++) {
      // Inhale
      await _runPhase('Inhale 🌬️', ex.inhale, expand: true);
      if (!_isRunning) break;

      // Hold
      if (ex.hold > 0) {
        await _runPhase('Hold 🫁', ex.hold, hold: true);
        if (!_isRunning) break;
      }

      // Exhale
      await _runPhase('Exhale 💨', ex.exhale, expand: false);
      if (!_isRunning) break;

      // Second hold for box breathing
      if (ex.name == 'Box Breathing') {
        await _runPhase('Hold 🫁', ex.hold, hold: true);
        if (!_isRunning) break;
      }

      if (mounted) setState(() => _cycleCount = cycle + 1);
    }

    if (mounted) {
      setState(() {
        _isRunning = false;
        _phase = _cycleCount >= 4 ? 'Great job! 🎉' : 'Stopped';
        _countdown = 0;
      });
      _breathController.animateTo(0.6,
          duration: const Duration(milliseconds: 800), curve: Curves.easeOut);
    }
  }

  Future<void> _runPhase(String phase, int seconds,
      {bool expand = false, bool hold = false}) async {
    if (!mounted) return;
    setState(() {
      _phase = phase;
      _countdown = seconds;
    });

    if (hold) {
      _breathController.stop();
    } else if (expand) {
      _breathController.animateTo(1.0,
          duration: Duration(seconds: seconds), curve: Curves.easeInOut);
    } else {
      _breathController.animateTo(0.6,
          duration: Duration(seconds: seconds), curve: Curves.easeInOut);
    }

    for (int i = seconds; i > 0 && _isRunning; i--) {
      if (mounted) setState(() => _countdown = i);
      await Future.delayed(const Duration(seconds: 1));
    }
  }

  void _stopBreathing() {
    setState(() {
      _isRunning = false;
      _phase = 'Ready';
      _countdown = 0;
    });
    _breathController.animateTo(0.6,
        duration: const Duration(milliseconds: 800), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final ex = _exercises[_selectedExercise];

    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F7),
      appBar: AppBar(
        title: const Text('Breathing Exercise'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Exercise selector
            Container(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                itemCount: _exercises.length,
                itemBuilder: (_, i) => _buildExerciseChip(i),
              ),
            ),
            const SizedBox(height: 16),
            // Breathing circle
            _buildBreathingCircle(ex),
            const SizedBox(height: 32),
            // Controls
            _buildControls(ex),
            const SizedBox(height: 24),
            // Tips
            _buildTipsSection(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseChip(int index) {
    final ex = _exercises[index];
    final selected = _selectedExercise == index;

    return GestureDetector(
      onTap: _isRunning
          ? null
          : () => setState(() => _selectedExercise = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 180,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? ex.color : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ex.color.withOpacity(selected ? 0.3 : 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(ex.icon,
                color: selected ? Colors.white : ex.color, size: 22),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ex.name,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: selected ? Colors.white : const Color(0xFF2D3748),
                  ),
                ),
                Text(
                  ex.benefit,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: selected ? Colors.white70 : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreathingCircle(_BreathExercise ex) {
    return Container(
      height: 260,
      alignment: Alignment.center,
      child: AnimatedBuilder(
        animation: _breathController,
        builder: (_, __) {
          final scale = _breathAnim.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring
              Container(
                width: 240 * scale,
                height: 240 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ex.color.withOpacity(0.08),
                ),
              ),
              // Middle ring
              Container(
                width: 200 * scale,
                height: 200 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ex.color.withOpacity(0.14),
                ),
              ),
              // Inner circle
              Container(
                width: 160 * scale,
                height: 160 * scale,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      ex.color,
                      ex.color.withOpacity(0.7),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: ex.color.withOpacity(0.4),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _phase,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: _phase.length > 8 ? 13 : 16,
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_countdown > 0)
                      Text(
                        '$_countdown',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    if (_cycleCount > 0)
                      Text(
                        'Cycle $_cycleCount/4',
                        style: GoogleFonts.poppins(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildControls(_BreathExercise ex) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          Text(
            ex.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: Colors.grey[600],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isRunning ? _stopBreathing : _startBreathing,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isRunning ? Colors.red[400] : ex.color,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded),
                  const SizedBox(width: 8),
                  Text(
                    _isRunning ? 'Stop Exercise' : 'Start Breathing',
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    final tips = [
      'Find a comfortable position — sitting or lying down',
      'Close your eyes for deeper focus',
      'Breathe through your nose when inhaling',
      'Allow your belly to rise as you inhale',
      'Practice regularly for best results',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb_outline,
                    color: Color(0xFFFFC107), size: 20),
                const SizedBox(width: 8),
                Text(
                  'Tips for best results',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: const Color(0xFF2D3748),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...tips.map((t) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          color: Color(0xFF26A69A), size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          t,
                          style: GoogleFonts.poppins(
                              fontSize: 13, color: Colors.grey[700], height: 1.5),
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _BreathExercise {
  final String name;
  final String description;
  final Color color;
  final int inhale;
  final int hold;
  final int exhale;
  final IconData icon;
  final String benefit;

  const _BreathExercise({
    required this.name,
    required this.description,
    required this.color,
    required this.inhale,
    required this.hold,
    required this.exhale,
    required this.icon,
    required this.benefit,
  });
}
