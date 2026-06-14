import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SleepTipsScreen extends StatelessWidget {
  const SleepTipsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F7),
      appBar: AppBar(
        title: const Text('Sleep Tips'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeroCard(),
            const SizedBox(height: 24),
            _buildSectionTitle('🌙 Evening Routine'),
            const SizedBox(height: 12),
            ..._eveningTips.map((t) => _buildTipCard(t)),
            const SizedBox(height: 24),
            _buildSectionTitle('🛏️ Sleep Hygiene'),
            const SizedBox(height: 12),
            ..._hygieneTips.map((t) => _buildTipCard(t)),
            const SizedBox(height: 24),
            _buildSectionTitle('❌ What to Avoid'),
            const SizedBox(height: 12),
            ..._avoidTips.map((t) => _buildAvoidCard(t)),
            const SizedBox(height: 24),
            _buildSleepScheduleCard(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF5C35A0), Color(0xFF7E57C2)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7E57C2).withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sleep Better Tonight',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Quality sleep is foundational to mental health. Adults need 7–9 hours per night for optimal wellbeing.',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Text('🌛', style: TextStyle(fontSize: 52)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF2D3748),
      ),
    );
  }

  Widget _buildTipCard(_TipItem tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tip.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvoidCard(_TipItem tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tip.emoji, style: const TextStyle(fontSize: 26)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tip.title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tip.description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.red[400],
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepScheduleCard() {
    final schedule = [
      ('8:00 PM', 'Dim lights, stop screen time'),
      ('9:00 PM', 'Relaxation routine (reading, meditation)'),
      ('9:30 PM', 'Prepare for bed, light stretching'),
      ('10:00 PM', 'Target sleep time'),
      ('6:00 AM', 'Target wake-up time (8 hrs sleep)'),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_outlined,
                  color: Color(0xFF7E57C2), size: 20),
              const SizedBox(width: 8),
              Text(
                'Ideal Sleep Schedule',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...schedule.asMap().entries.map((e) {
            final isLast = e.key == schedule.length - 1;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF7E57C2),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 36,
                        color: const Color(0xFF7E57C2).withOpacity(0.2),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 70,
                          child: Text(
                            e.value.$1,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: const Color(0xFF7E57C2),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            e.value.$2,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  static final _eveningTips = [
    _TipItem('📵', 'No screens 1 hour before bed',
        'Blue light from phones and tablets suppresses melatonin production, making it harder to fall asleep.'),
    _TipItem('🛁', 'Take a warm bath or shower',
        'A warm bath 1–2 hours before bed can lower your core body temperature, signaling sleep time.'),
    _TipItem('📚', 'Read a physical book',
        'Reading a calming book (not on a screen) is an excellent way to wind down and transition to sleep.'),
    _TipItem('🧘', 'Practice mindfulness or meditation',
        'Even 10 minutes of mindfulness can calm racing thoughts and prepare your mind for rest.'),
  ];

  static final _hygieneTips = [
    _TipItem('🌡️', 'Keep your room cool (65–68°F / 18–20°C)',
        'Your body temperature drops to initiate sleep. A cool room supports this natural process.'),
    _TipItem('🌑', 'Make it dark',
        'Use blackout curtains or a sleep mask. Even small amounts of light can disrupt melatonin.'),
    _TipItem('🔇', 'Minimize noise',
        'Use earplugs, white noise, or a fan to mask disruptive sounds in your environment.'),
    _TipItem('⏰', 'Consistent sleep schedule',
        'Going to bed and waking up at the same time every day (including weekends) regulates your circadian rhythm.'),
  ];

  static final _avoidTips = [
    _TipItem('☕', 'Caffeine after 2 PM',
        'Caffeine has a half-life of 5–7 hours. Even afternoon coffee can affect sleep quality.'),
    _TipItem('🍷', 'Alcohol before bed',
        'Alcohol may help you fall asleep but disrupts REM sleep, leaving you less rested.'),
    _TipItem('🍕', 'Heavy meals close to bedtime',
        'Eating large meals within 3 hours of sleep can cause discomfort and acid reflux.'),
    _TipItem('😰', 'Stressful activities or news',
        'Avoid work emails, news, or stressful conversations in the hour before bed.'),
  ];
}

class _TipItem {
  final String emoji;
  final String title;
  final String description;

  const _TipItem(this.emoji, this.title, this.description);
}
