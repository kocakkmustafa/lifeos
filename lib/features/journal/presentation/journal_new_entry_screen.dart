import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/memory/smart_memory_service.dart';
import 'package:lifeos/features/journal/journal_logic.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

class JournalNewEntryScreen extends ConsumerStatefulWidget {
  const JournalNewEntryScreen({super.key});

  @override
  ConsumerState<JournalNewEntryScreen> createState() =>
      _JournalNewEntryScreenState();
}

class _JournalNewEntryScreenState extends ConsumerState<JournalNewEntryScreen> {
  final _controller = TextEditingController();
  final _speech = stt.SpeechToText();
  bool _loading = false;
  bool _isListening = false;
  bool _speechEnabled = false;
  String _textBeforeListening = '';
  File? _selectedImage;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
  }

  Future<bool> _initSpeech() async {
    try {
      _speechEnabled = await _speech.initialize(
        onStatus: (status) {
          if (status == 'notListening' || status == 'done') {
            if (mounted) setState(() => _isListening = false);
          }
        },
        onError: (errorNotification) {
          if (mounted) setState(() => _isListening = false);
        },
      );
      return _speechEnabled;
    } catch (e) {
      debugPrint('Speech initialization failed: $e');
      _speechEnabled = false;
      return false;
    }
  }

  Future<void> _startListening() async {
    if (!_speechEnabled) {
      bool available = await _initSpeech();
      if (!available) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone not available')),
        );
        return;
      }
    }

    _textBeforeListening = _controller.text;
    setState(() => _isListening = true);

    try {
      await _speech.listen(
        onResult: (result) {
          setState(() {
            final newWords = result.recognizedWords;
            if (_textBeforeListening.isEmpty) {
              _controller.text = newWords;
            } else {
              _controller.text = '\$_textBeforeListening \$newWords';
            }
            _controller.selection = TextSelection.fromPosition(
              TextPosition(offset: _controller.text.length),
            );
          });
        },
        listenFor: const Duration(seconds: 300),
        pauseFor: const Duration(seconds: 10),
        localeId: 'en_US',
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.dictation,
        ),
      );
    } catch (e) {
      setState(() => _isListening = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listening failed: \$e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _speech.cancel();
    super.dispose();
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, maxWidth: 1024);
      if (picked != null) {
        setState(() => _selectedImage = File(picked.path));
      }
    } catch (e) {
      debugPrint('Image picker error: \$e');
      if (source == ImageSource.camera &&
          e.toString().contains('cameraDelegate')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Camera not directly supported on this Mac, opening Gallery instead.'),
            duration: Duration(seconds: 3),
          ),
        );
        await _pickImage(ImageSource.gallery);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to pick image: \$e')),
        );
      }
    }
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    setState(() => _loading = true);
    try {
      if (text.isNotEmpty) {
        final dateKey = DateTime.now().toIso8601String().split('T').first;
        await HiveService.writeDailyNote(dateKey, text);
      }

      final result = await ZReportProcessor.processZReport(text,
          imageFile: _selectedImage);
      await SmartMemoryService.checkForWeeklySummary();

      if (!mounted) return;

      _controller.clear();
      setState(() => _selectedImage = null);

      _showSuccessDialog(result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Analysis failed: \$e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showSuccessDialog(ZReportResult result) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: GlassTheme.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: GlassTheme.glassBorder, width: 1),
          ),
          title:
              const Text('🤖 Z Report', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:
                      _sentimentColor(result.sentiment).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.fromBorderSide(BorderSide(
                      color: _sentimentColor(result.sentiment)
                          .withValues(alpha: 0.5))),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(_sentimentEmoji(result.sentiment),
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            result.summary.isNotEmpty
                                ? result.summary
                                : 'Analysis complete.',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    if (result.advice.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: Colors.white24),
                      const SizedBox(height: 8),
                      const Text('💡 Advice:',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white70)),
                      const SizedBox(height: 2),
                      Text(result.advice,
                          style: const TextStyle(
                              color: Colors.white54,
                              fontStyle: FontStyle.italic)),
                    ],
                  ],
                ),
              ),
              if (result.savedTitles.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Auto-logged:',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                ...result.savedTitles.map((t) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 18, color: GlassTheme.accentGreen),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(t,
                                  style:
                                      const TextStyle(color: Colors.white70))),
                        ],
                      ),
                    )),
              ],
              if (result.habitsDetected.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Habits detected:',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: result.habitsDetected
                      .map((h) => Chip(
                            label: Text(h,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.white)),
                            backgroundColor:
                                GlassTheme.glassWhite.withValues(alpha: 0.1),
                            side: BorderSide.none,
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context); // Close the modal
              },
              child: const Text('Got it',
                  style: TextStyle(color: GlassTheme.accentGreen)),
            ),
          ],
        );
      },
    );
  }

  String _sentimentEmoji(String sentiment) {
    switch (sentiment) {
      case 'positive':
        return '😊';
      case 'negative':
        return '😔';
      default:
        return '😐';
    }
  }

  Color _sentimentColor(String sentiment) {
    switch (sentiment) {
      case 'positive':
        return GlassTheme.accentGreen;
      case 'negative':
        return GlassTheme.accentOrange;
      default:
        return Colors.blueAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('New Entry', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isListening ? _stopListening : _startListening,
        backgroundColor: _isListening
            ? Colors.redAccent
            : GlassTheme.glassWhite.withValues(alpha: 0.2),
        elevation: 0,
        child: Icon(_isListening ? Icons.stop : Icons.mic, color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: GlassTheme.black,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24), topRight: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('How was your day?',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text(
                'Mention movies, books, or games and they will be auto-logged.',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 20),
            Expanded(
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16),
                        decoration: const InputDecoration(
                          hintText: 'e.g. I watched Inception today...',
                          hintStyle: TextStyle(color: Colors.white30),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    if (_selectedImage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(_selectedImage!,
                                  height: 100, width: 100, fit: BoxFit.cover),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedImage = null),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.photo_library, color: Colors.white54),
                  tooltip: 'Gallery',
                  onPressed: () => _pickImage(ImageSource.gallery),
                ),
                IconButton(
                  icon: const Icon(Icons.camera_alt, color: Colors.white54),
                  tooltip: 'Camera',
                  onPressed: () => _pickImage(ImageSource.camera),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loading ? null : _analyze,
              style: ElevatedButton.styleFrom(
                backgroundColor: GlassTheme.accentGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.auto_awesome),
              label: Text(_loading ? 'Analyzing…' : 'Analyze & Auto-Log',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
