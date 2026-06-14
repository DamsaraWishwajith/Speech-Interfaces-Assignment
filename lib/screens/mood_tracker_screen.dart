import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../providers/mood_provider.dart';
import '../models/mood_entry.dart';
import '../services/emotion_detection_service.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerScreenState();
}

class _MoodTrackerScreenState extends State<MoodTrackerScreen> {
  String _selectedMood = 'Happy';
  final _noteController = TextEditingController();

  final _moods = [
    _MoodOption('😊', 'Happy', const Color(0xFFFFC107)),
    _MoodOption('😔', 'Sad', const Color(0xFF5C6BC0)),
    _MoodOption('😤', 'Stressed', const Color(0xFFEF5350)),
    _MoodOption('😌', 'Calm', const Color(0xFF26A69A)),
    _MoodOption('😰', 'Anxious', const Color(0xFFAB47BC)),
    _MoodOption('😠', 'Angry', const Color(0xFFFF7043)),
    _MoodOption('😴', 'Tired', const Color(0xFF78909C)),
    _MoodOption('🤩', 'Excited', const Color(0xFF29B6F6)),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MoodProvider>().loadMoods();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F7),
      appBar: AppBar(
        title: const Text('Mood Tracker'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<MoodProvider>(
        builder: (_, provider, __) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLogMoodCard(context, provider),
                const SizedBox(height: 24),
                _buildMoodHistory(provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLogMoodCard(BuildContext context, MoodProvider provider) {
    final selectedOption =
        _moods.firstWhere((m) => m.label == _selectedMood, orElse: () => _moods.first);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF26A69A).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.mood, color: Color(0xFF26A69A), size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'How are you feeling?',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: const Color(0xFF2D3748),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // ── Speak Your Mood button ──
          _SpeakMoodButton(
            onMoodDetected: (mood) {
              setState(() => _selectedMood = mood);
            },
          ),
          const SizedBox(height: 16),
          // Mood selection grid
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: _moods.map((m) {
              final selected = _selectedMood == m.label;
              return GestureDetector(
                onTap: () => setState(() => _selectedMood = m.label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: selected
                        ? m.color.withOpacity(0.15)
                        : const Color(0xFFF5F9FA),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? m.color : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(m.emoji, style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 4),
                      Text(
                        m.label,
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected ? m.color : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          // Selected mood display
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selectedOption.color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(selectedOption.emoji,
                    style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Feeling $_selectedMood',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: selectedOption.color,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      DateFormat('MMM d, yyyy - h:mm a').format(DateTime.now()),
                      style: GoogleFonts.poppins(
                          fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Note
          // TextField(
          //   controller: _noteController,
          //   maxLines: 3,
          //   style: GoogleFonts.poppins(fontSize: 13),
          //   decoration: InputDecoration(
          //     hintText: 'Add a note about how you feel... (optional)',
          //     hintStyle:
          //         GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
          //     filled: true,
          //     fillColor: const Color(0xFFF5F9FA),
          //     border: OutlineInputBorder(
          //       borderRadius: BorderRadius.circular(14),
          //       borderSide: BorderSide.none,
          //     ),
          //     contentPadding: const EdgeInsets.all(14),
          //   ),
          // ),
          const SizedBox(height: 16),
          // Save button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: provider.loading
                  ? null
                  : () async {
                      await provider.addMood(
                          _selectedMood, _noteController.text);
                      _noteController.clear();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                '${selectedOption.emoji} $_selectedMood logged!'),
                            backgroundColor: selectedOption.color,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF26A69A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: provider.loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : Text(
                      'Log Mood',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600, fontSize: 15),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodHistory(MoodProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Mood History',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: const Color(0xFF2D3748),
              ),
            ),
            Text(
              '${provider.moods.length} entries',
              style: GoogleFonts.poppins(
                  fontSize: 12, color: const Color(0xFF26A69A)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (provider.loading)
          const Center(child: CircularProgressIndicator())
        else if (provider.moods.isEmpty)
          _buildEmptyState()
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: provider.moods.length,
            itemBuilder: (_, i) => _buildMoodTile(provider.moods[i], provider),
          ),
      ],
    );
  }

  Widget _buildMoodTile(MoodEntry entry, MoodProvider provider) {
    final option = _moods.firstWhere((m) => m.label == entry.mood,
        orElse: () => _moods.first);

    return Dismissible(
      key: Key('mood_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (_) => provider.deleteMood(entry.id!),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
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
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: option.color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(option.emoji,
                    style: const TextStyle(fontSize: 22)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.mood,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: option.color,
                    ),
                  ),
                  if (entry.note.isNotEmpty)
                    Text(
                      entry.note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                          fontSize: 12, color: Colors.grey[600]),
                    ),
                  Text(
                    DateFormat('MMM d, h:mm a').format(entry.dateTime),
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.mood_outlined, size: 60, color: Colors.grey[300]),
            const SizedBox(height: 12),
            Text(
              'No moods logged yet',
              style:
                  GoogleFonts.poppins(color: Colors.grey[500], fontSize: 15),
            ),
            Text(
              'Log your first mood above!',
              style: GoogleFonts.poppins(
                  color: Colors.grey[400], fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Speak Mood Button — listens, detects mood, no TTS reply
// ─────────────────────────────────────────────────────────────
class _SpeakMoodButton extends StatefulWidget {
  final void Function(String mood) onMoodDetected;

  const _SpeakMoodButton({required this.onMoodDetected});

  @override
  State<_SpeakMoodButton> createState() => _SpeakMoodButtonState();
}

class _SpeakMoodButtonState extends State<_SpeakMoodButton>
    with SingleTickerProviderStateMixin {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _isInitialized = false;
  String _statusText = 'Tap mic to speak your mood';
  String _lastWords = '';   // ← accumulates partial words to fix race condition
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  /// Maps EmotionDetectionService labels to mood grid labels
  static const _emotionToMood = {
    'Happy': 'Happy',
    'Sad': 'Sad',
    'Stressed': 'Stressed',
    'Anxious': 'Anxious',
    'Angry': 'Angry',
    'Neutral': 'Calm',
    'Crisis': 'Stressed',
  };

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.28).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _isInitialized = await _speech.initialize(
      onStatus: (status) {
        // onStatus fires BEFORE onResult on some platforms — use _lastWords
        if ((status == 'done' || status == 'notListening') && _isListening) {
          _stopListening(text: _lastWords.isEmpty ? null : _lastWords);
        }
      },
      onError: (_) {
        if (!mounted) return;
        _pulseController.stop();
        _pulseController.reset();
        setState(() {
          _isListening = false;
          _lastWords = '';
          _statusText = 'Tap mic to speak your mood';
        });
      },
    );
  }

  Future<void> _startListening() async {
    if (!_isInitialized) {
      _isInitialized = await _speech.initialize();
    }
    if (!_isInitialized || !mounted) return;

    setState(() {
      _isListening = true;
      _lastWords = '';
      _statusText = 'Listening…';
    });
    _pulseController.repeat(reverse: true);

    await _speech.listen(
      onResult: (result) {
        // Always store latest words (partial or final)
        setState(() => _lastWords = result.recognizedWords);
        if (result.finalResult) {
          _stopListening(text: result.recognizedWords);
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 15),
        pauseFor: const Duration(seconds: 2),
        localeId: 'en_US',
        cancelOnError: true,
        partialResults: true,  // capture words as you speak
      ),
    );
  }

  void _stopListening({String? text}) {
    if (!_isListening) return; // guard against double-call
    _speech.stop();
    _pulseController.stop();
    _pulseController.reset();

    if (!mounted) return;

    final words = (text ?? _lastWords).trim();

    if (words.isNotEmpty) {
      final result = EmotionDetectionService.detect(words);
      final moodLabel = _emotionToMood[result.label] ?? 'Happy';

      setState(() {
        _isListening = false;
        _statusText = 'Detected: $moodLabel';
        // keep _lastWords so the transcription stays visible
      });
      widget.onMoodDetected(moodLabel);

      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _statusText = 'Tap mic to speak your mood';
            _lastWords = '';
          });
        }
      });
    } else {
      setState(() {
        _isListening = false;
        _lastWords = '';
        _statusText = 'Tap mic to speak your mood';
      });
    }
  }

  @override
  void dispose() {
    _speech.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDetected = _statusText.startsWith('Detected');
    final showWords = _lastWords.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _isListening ? () => _stopListening() : _startListening,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              gradient: _isListening
                  ? const LinearGradient(
                      colors: [Color(0xFFEF5350), Color(0xFFFF7043)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : isDetected
                      ? const LinearGradient(
                          colors: [Color(0xFF43A047), Color(0xFF26A69A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [Color(0xFF26A69A), Color(0xFF00BCD4)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (_isListening
                          ? const Color(0xFFEF5350)
                          : isDetected
                              ? const Color(0xFF43A047)
                              : const Color(0xFF26A69A))
                      .withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (_, child) => Transform.scale(
                    scale: _isListening ? _pulseAnimation.value : 1.0,
                    child: child,
                  ),
                  child: Icon(
                    _isListening
                        ? Icons.stop_rounded
                        : isDetected
                            ? Icons.check_circle_rounded
                            : Icons.mic_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  _isListening ? 'Tap to stop' : _statusText,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
        // ── Live transcription text ──
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: showWords
              ? Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F7F7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDetected
                          ? const Color(0xFF43A047).withOpacity(0.4)
                          : const Color(0xFF26A69A).withOpacity(0.3),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.record_voice_over_rounded,
                        size: 15,
                        color: isDetected
                            ? const Color(0xFF43A047)
                            : const Color(0xFF26A69A),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _lastWords,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFF2D3748),
                            fontStyle: _isListening
                                ? FontStyle.italic
                                : FontStyle.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}


// ─────────────────────────────────────────────────────────────

class _MoodOption {
  final String emoji;
  final String label;
  final Color color;

  const _MoodOption(this.emoji, this.label, this.color);
}
