import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../services/voice_service.dart';
import '../services/emotion_detection_service.dart';
import 'emergency_help_screen.dart';

class VoiceAssistantScreen extends StatefulWidget {
  const VoiceAssistantScreen({super.key});

  @override
  State<VoiceAssistantScreen> createState() => _VoiceAssistantScreenState();
}

class _VoiceAssistantScreenState extends State<VoiceAssistantScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnim;

  final List<_ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _welcomeMessage();
    });
  }

  Future<void> _welcomeMessage() async {
    final voiceService =
        context.read<AppProvider>().voiceService;
    const welcome =
        "Hi! I'm MindEase, your mental wellness companion. I'm here to listen and support you. Tap the microphone and tell me how you're feeling today.";
    _addMessage(welcome, isAssistant: true);
    await voiceService.speakText(welcome);
  }

  void _addMessage(String text, {required bool isAssistant, EmotionResult? emotion}) {
    setState(() {
      _messages.add(_ChatMessage(
        text: text,
        isAssistant: isAssistant,
        emotion: emotion,
        time: DateTime.now(),
      ));
    });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F7),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildAvatarSection(),
          Expanded(child: _buildChatList()),
          _buildInputSection(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(
        'MindEase VUI',
        style: GoogleFonts.poppins(
            fontWeight: FontWeight.w700, color: const Color(0xFF2D3748)),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded,
            color: Color(0xFF2D3748)),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.emergency_outlined, color: Color(0xFFEF5350)),
          tooltip: 'Emergency Help',
          onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const EmergencyHelpScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.refresh_rounded, color: Color(0xFF26A69A)),
          tooltip: 'Clear Chat',
          onPressed: () {
            setState(() => _messages.clear());
            context.read<AppProvider>().voiceService.clearConversation();
            _welcomeMessage();
          },
        ),
      ],
    );
  }

  Widget _buildAvatarSection() {
    return Consumer<AppProvider>(
      builder: (_, appProvider, __) {
        final voice = appProvider.voiceService;
        return ListenableBuilder(
          listenable: voice,
          builder: (_, __) {
            final isListening = voice.state == VoiceState.listening;
            final isSpeaking = voice.state == VoiceState.speaking;
            final isProcessing = voice.state == VoiceState.processing;

            return Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  // Avatar with pulse ring
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isListening) ...[
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (_, __) => Transform.scale(
                            scale: _pulseAnim.value * 1.3,
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF26A69A).withOpacity(0.15),
                              ),
                            ),
                          ),
                        ),
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (_, __) => Transform.scale(
                            scale: _pulseAnim.value * 1.15,
                            child: Container(
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF26A69A).withOpacity(0.2),
                              ),
                            ),
                          ),
                        ),
                      ],
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isListening
                                ? [const Color(0xFF26A69A), const Color(0xFF0D7377)]
                                : isSpeaking
                                    ? [const Color(0xFF5C6BC0), const Color(0xFF3949AB)]
                                    : [const Color(0xFF4DB6AC), const Color(0xFF26A69A)],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF26A69A).withOpacity(0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          isListening
                              ? Icons.mic
                              : isSpeaking
                                  ? Icons.volume_up_rounded
                                  : isProcessing
                                      ? Icons.psychology_outlined
                                      : Icons.self_improvement,
                          color: Colors.white,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // State label
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      isListening
                          ? '🎙️ Listening...'
                          : isSpeaking
                              ? '🔊 Speaking...'
                              : isProcessing
                                  ? '🧠 Understanding...'
                                  : '💬 Ready to listen',
                      key: ValueKey(voice.state),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: const Color(0xFF26A69A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (isListening) ...[
                    const SizedBox(height: 8),
                    _buildSoundWave(voice.soundLevel),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSoundWave(double level) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (_, __) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(7, (i) {
            final h = (sin(_waveController.value * 2 * pi + i * 0.8) + 1) / 2;
            final barHeight = 4.0 + h * (level + 4) * 2;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 4,
              height: barHeight.clamp(4.0, 30.0),
              decoration: BoxDecoration(
                color: const Color(0xFF26A69A),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildChatList() {
    return Consumer<AppProvider>(
      builder: (_, appProvider, __) {
        final voice = appProvider.voiceService;
        return ListenableBuilder(
          listenable: voice,
          builder: (_, __) {
            // Push incoming recognized text and response into chat
            if (voice.recognizedText.isNotEmpty &&
                voice.state == VoiceState.speaking) {
              final userMsg = voice.recognizedText;
              final botMsg = voice.responseText;
              final emotion = voice.lastEmotion;

              final alreadyAdded = _messages.any(
                  (m) => !m.isAssistant && m.text == userMsg);
              if (!alreadyAdded) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _addMessage(userMsg, isAssistant: false);
                  _addMessage(botMsg, isAssistant: true, emotion: emotion);

                  if (emotion?.isCrisis == true) {
                    Future.delayed(const Duration(seconds: 2), () {
                      if (mounted) {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const EmergencyHelpScreen()));
                      }
                    });
                  }
                });
              }
            }

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (_, i) => _buildChatBubble(_messages[i]),
            );
          },
        );
      },
    );
  }

  Widget _buildChatBubble(_ChatMessage msg) {
    final isAssistant = msg.isAssistant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            isAssistant ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (isAssistant) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                    colors: [Color(0xFF26A69A), Color(0xFF0D7377)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.self_improvement,
                  color: Colors.white, size: 16),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isAssistant
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isAssistant ? Colors.white : const Color(0xFF26A69A),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isAssistant ? 4 : 18),
                      bottomRight: Radius.circular(isAssistant ? 18 : 4),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (msg.emotion != null && isAssistant)
                        _buildEmotionBadge(msg.emotion!),
                      Text(
                        msg.text,
                        style: GoogleFonts.poppins(
                          fontSize: 13.5,
                          color: isAssistant
                              ? const Color(0xFF2D3748)
                              : Colors.white,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(msg.time),
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          if (!isAssistant) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildEmotionBadge(EmotionResult emotion) {
    final colors = {
      EmotionType.sad: const Color(0xFF5C6BC0),
      EmotionType.stressed: const Color(0xFFEF5350),
      EmotionType.anxious: const Color(0xFFAB47BC),
      EmotionType.angry: const Color(0xFFFF7043),
      EmotionType.happy: const Color(0xFFFFC107),
      EmotionType.neutral: const Color(0xFF26A69A),
      EmotionType.crisis: const Color(0xFFEF5350),
    };
    final emojis = {
      EmotionType.sad: '😔',
      EmotionType.stressed: '😤',
      EmotionType.anxious: '😰',
      EmotionType.angry: '😠',
      EmotionType.happy: '😊',
      EmotionType.neutral: '😐',
      EmotionType.crisis: '🆘',
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: (colors[emotion.emotion] ?? const Color(0xFF26A69A))
              .withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '${emojis[emotion.emotion] ?? ''} ${emotion.label} detected',
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: colors[emotion.emotion] ?? const Color(0xFF26A69A),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection() {
    return Consumer<AppProvider>(
      builder: (_, appProvider, __) {
        final voice = appProvider.voiceService;
        return ListenableBuilder(
          listenable: voice,
          builder: (_, __) {
            final isListening = voice.state == VoiceState.listening;
            final isSpeaking = voice.state == VoiceState.speaking;
            final isProcessing = voice.state == VoiceState.processing;
            final busy = isListening || isSpeaking || isProcessing;

            return Container(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 12,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Text input
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F7F7),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _textController,
                        enabled: !busy,
                        style: GoogleFonts.poppins(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Type how you feel...',
                          hintStyle: GoogleFonts.poppins(
                              color: Colors.grey[400], fontSize: 13),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (text) {
                          if (text.trim().isNotEmpty) {
                            _handleTextInput(text.trim(), voice);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Send text button
                  GestureDetector(
                    onTap: busy
                        ? null
                        : () {
                            final text = _textController.text.trim();
                            if (text.isNotEmpty) {
                              _handleTextInput(text, voice);
                            }
                          },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: busy
                            ? Colors.grey[300]
                            : const Color(0xFF26A69A).withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Mic button
                  GestureDetector(
                    onTap: () async {
                      if (isListening) {
                        await voice.stopListening();
                      } else if (isSpeaking) {
                        await voice.stopSpeaking();
                      } else {
                        await voice.startListening();
                      }
                    },
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (_, __) => Transform.scale(
                        scale: isListening ? _pulseAnim.value : 1.0,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isListening
                                  ? [
                                      const Color(0xFFEF5350),
                                      const Color(0xFFE53935)
                                    ]
                                  : isSpeaking
                                      ? [
                                          const Color(0xFF5C6BC0),
                                          const Color(0xFF3949AB)
                                        ]
                                      : [
                                          const Color(0xFF26A69A),
                                          const Color(0xFF0D7377)
                                        ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (isListening
                                        ? const Color(0xFFEF5350)
                                        : const Color(0xFF26A69A))
                                    .withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Icon(
                            isListening
                                ? Icons.stop_rounded
                                : isSpeaking
                                    ? Icons.volume_off_rounded
                                    : Icons.mic,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _handleTextInput(String text, VoiceService voice) {
    _textController.clear();
    _addMessage(text, isAssistant: false);
    final result = EmotionDetectionService.detect(text);
    _addMessage(result.response, isAssistant: true, emotion: result);
    voice.speakText(result.response);

    if (result.isCrisis && mounted) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const EmergencyHelpScreen()));
        }
      });
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class _ChatMessage {
  final String text;
  final bool isAssistant;
  final EmotionResult? emotion;
  final DateTime time;

  _ChatMessage({
    required this.text,
    required this.isAssistant,
    this.emotion,
    required this.time,
  });
}
