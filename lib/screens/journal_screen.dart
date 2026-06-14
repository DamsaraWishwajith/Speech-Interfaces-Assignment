import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../providers/journal_provider.dart';
import '../models/journal_entry.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<JournalProvider>().loadEntries();
    });
  }

  void _openEntryEditor({JournalEntry? existing}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JournalEditor(existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F7),
      appBar: AppBar(
        title: const Text('My Journal'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEntryEditor(),
        backgroundColor: const Color(0xFF5C6BC0),
        icon: const Icon(Icons.edit_outlined, color: Colors.white),
        label: Text(
          'New Entry',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: Consumer<JournalProvider>(
        builder: (_, provider, __) {
          if (provider.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.entries.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 80),
            itemCount: provider.entries.length,
            itemBuilder: (_, i) => _buildEntryCard(provider.entries[i], provider),
          );
        },
      ),
    );
  }

  Widget _buildEntryCard(JournalEntry entry, JournalProvider provider) {
    return Dismissible(
      key: Key('journal_${entry.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.red),
      ),
      onDismissed: (_) => provider.deleteEntry(entry.id!),
      child: GestureDetector(
        onTap: () => _openEntryEditor(existing: entry),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF5C6BC0).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.book_outlined,
                            color: Color(0xFF5C6BC0), size: 16),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DateFormat('EEEE').format(entry.dateTime),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: const Color(0xFF5C6BC0),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    DateFormat('MMM d, h:mm a').format(entry.dateTime),
                    style: GoogleFonts.poppins(
                        fontSize: 11, color: Colors.grey[400]),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Text(
                entry.entry,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  color: const Color(0xFF2D3748),
                  height: 1.6,
                ),
              ),
              if (entry.entry.length > 200) ...[
                const SizedBox(height: 6),
                Text(
                  'Tap to read more...',
                  style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: const Color(0xFF5C6BC0),
                      fontStyle: FontStyle.italic),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFF5C6BC0).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.book_outlined,
                  size: 50, color: Color(0xFF5C6BC0)),
            ),
            const SizedBox(height: 20),
            Text(
              'Your journal is empty',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: const Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Writing down your thoughts is a great way to process emotions and track your mental wellbeing.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                  fontSize: 13, color: Colors.grey[500], height: 1.6),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _openEntryEditor(),
              icon: const Icon(Icons.edit_outlined),
              label: Text('Write First Entry',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C6BC0),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JournalEditor extends StatefulWidget {
  final JournalEntry? existing;

  const _JournalEditor({this.existing});

  @override
  State<_JournalEditor> createState() => _JournalEditorState();
}

class _JournalEditorState extends State<_JournalEditor>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _controller;
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _saving = false;
  bool _isListening = false;
  bool _sttAvailable = false;
  String _liveWords = '';

  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existing?.entry ?? '');

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _initSpeech();
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _stopListening();
        }
      },
      onError: (_) => _stopListening(),
    );
    if (mounted) setState(() => _sttAvailable = available);
  }

  Future<void> _startListening() async {
    if (!_sttAvailable || _isListening) return;

    // Save cursor position to append after existing text
    final currentText = _controller.text;

    setState(() {
      _isListening = true;
      _liveWords = '';
    });

    await _speech.listen(
      onResult: (result) {
        setState(() => _liveWords = result.recognizedWords);

        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          // Append spoken text (with a space if there's existing text)
          final prefix = currentText.isEmpty || currentText.endsWith(' ')
              ? currentText
              : '$currentText ';
          _controller.text = '$prefix${result.recognizedWords}';
          // Move cursor to end
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
          setState(() {
            _liveWords = '';
            _isListening = false;
          });
        }
      },
      listenOptions: stt.SpeechListenOptions(
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 4),
        localeId: 'en_US',
        cancelOnError: true,
        partialResults: true,
        listenMode: stt.ListenMode.dictation,
      ),
    );
  }

  Future<void> _stopListening() async {
    if (!_isListening) return;
    await _speech.stop();
    setState(() {
      _isListening = false;
      _liveWords = '';
    });
  }

  @override
  void dispose() {
    _speech.cancel();
    _controller.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  int get _wordCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              // ── Drag handle ─────────────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // ── Header row ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.existing == null
                              ? 'New Journal Entry'
                              : 'Edit Entry',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        Text(
                          DateFormat('EEEE, MMMM d, yyyy')
                              .format(DateTime.now()),
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: Colors.grey[500]),
                        ),
                      ],
                    ),
                    // Save button
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () async {
                              if (_controller.text.trim().isEmpty) return;
                              if (_isListening) await _stopListening();
                              setState(() => _saving = true);
                              final provider = context.read<JournalProvider>();
                              if (widget.existing == null) {
                                await provider
                                    .addEntry(_controller.text.trim());
                              } else {
                                await provider.updateEntry(widget.existing!
                                    .copyWith(
                                        entry: _controller.text.trim()));
                              }
                              if (context.mounted) Navigator.pop(context);
                            },
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))
                          : Text(
                              'Save',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF5C6BC0),
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // ── Live listening banner ────────────────────────────────────
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                child: _isListening
                    ? Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        color: const Color(0xFF5C6BC0).withOpacity(0.08),
                        child: Row(
                          children: [
                            AnimatedBuilder(
                              animation: _pulseController,
                              builder: (_, __) => Transform.scale(
                                scale: _pulseAnim.value,
                                child: Container(
                                  width: 10,
                                  height: 10,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFEF5350),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _liveWords.isEmpty
                                    ? 'Listening… speak now'
                                    : _liveWords,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF5C6BC0),
                                  fontStyle: _liveWords.isEmpty
                                      ? FontStyle.italic
                                      : FontStyle.normal,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            GestureDetector(
                              onTap: _stopListening,
                              child: const Icon(Icons.stop_circle_outlined,
                                  color: Color(0xFFEF5350), size: 22),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),

              // ── Text area ───────────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    expands: true,
                    keyboardType: TextInputType.multiline,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.7,
                      color: const Color(0xFF2D3748),
                    ),
                    decoration: InputDecoration(
                      hintText:
                          'How are you feeling today? Tap 🎙️ to dictate or type freely...',
                      hintStyle: GoogleFonts.poppins(
                          color: Colors.grey[400], fontSize: 13.5),
                      border: InputBorder.none,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),

              // ── Bottom toolbar ───────────────────────────────────────────
              Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 10,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border:
                      Border(top: BorderSide(color: Colors.grey.shade100)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 8,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Word count
                    Expanded(
                      child: AnimatedBuilder(
                        animation: _controller,
                        builder: (_, __) => Text(
                          '$_wordCount words',
                          style: GoogleFonts.poppins(
                              fontSize: 12, color: Colors.grey[400]),
                        ),
                      ),
                    ),

                    // Clear button (only when has text)
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (_, __) => _controller.text.isNotEmpty
                          ? Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () {
                                  _controller.clear();
                                  setState(() {});
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Clear',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // ── Mic button ──────────────────────────────────────
                    GestureDetector(
                      onTap: _sttAvailable
                          ? (_isListening
                              ? _stopListening
                              : _startListening)
                          : null,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (_, __) => Transform.scale(
                          scale: _isListening ? _pulseAnim.value : 1.0,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: _isListening
                                    ? [
                                        const Color(0xFFEF5350),
                                        const Color(0xFFC62828),
                                      ]
                                    : _sttAvailable
                                        ? [
                                            const Color(0xFF5C6BC0),
                                            const Color(0xFF3949AB),
                                          ]
                                        : [
                                            Colors.grey.shade400,
                                            Colors.grey.shade500,
                                          ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: (_isListening
                                          ? const Color(0xFFEF5350)
                                          : const Color(0xFF5C6BC0))
                                      .withOpacity(0.4),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              _isListening
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
