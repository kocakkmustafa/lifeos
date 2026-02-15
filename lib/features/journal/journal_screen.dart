import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../../app/drawer/app_drawer.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../core/storage/hive_service.dart';
import '../memory/smart_memory_service.dart';
import 'journal_logic.dart';

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  final _controller = TextEditingController();
  final _speech = stt.SpeechToText();
  bool _loading = false;
  bool _isListening = false;
// ... existing state ...
  bool _speechEnabled = false;
  String _textBeforeListening = '';
  File? _selectedImage;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // _initSpeech removed from here for safety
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

  // ... dispose ...

  // ... _toggleListening removed (it was commented out in my thought but valid in file) ... I will replace it if it was used, 
  // but looking at the file content, _toggleListening is unused (lines 58-103). 
  // The FAB uses _startListening directly (line 329).
  // Wait, line 329 uses `_isListening ? _stopListening : _startListening`.
  // The methods implemented at 110 and 151 are used.
  // The method `_toggleListening` at 58 seems unused or legacy. I'll just leave it or ignore it if I replacing _startListening.
  // I will focus on replacing the methods I need.
  
  // Re-implementing _startListening
  // _textBeforeListening definition is at 108.
  
  Future<void> _startListening() async {
    if (!_speechEnabled) {
       bool available = await _initSpeech();
       if(!available) {
         if(!mounted) return;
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
               _controller.text = '$_textBeforeListening $newWords';
            }
             // Move cursor to end
             _controller.selection = TextSelection.fromPosition(
               TextPosition(offset: _controller.text.length),
             );
          });
        },
        listenFor: const Duration(seconds: 300), // 5 minutes max per session
        pauseFor: const Duration(seconds: 10), // Stop if silence for 10s
        partialResults: true,
        localeId: 'en_US', // Default to English for now, or system default
        cancelOnError: true,
        listenMode: stt.ListenMode.dictation,
      );
    } catch (e) {
      setState(() => _isListening = false);
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Listening failed: $e')),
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
      debugPrint('Image picker error: $e');
      // Smart Fallback for Desktop/Missing Camera Delegate
      if (source == ImageSource.camera && e.toString().contains('cameraDelegate')) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera not directly supported on this Mac, opening Gallery instead.'),
            duration: Duration(seconds: 3),
          ),
        );
        // Recursive fallback to gallery
        await _pickImage(ImageSource.gallery);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty && _selectedImage == null) return;

    setState(() => _loading = true);
    try {
      // 1. Save Daily Note (Essential for Smart Memory)
      if (text.isNotEmpty) {
        final dateKey = DateTime.now().toIso8601String().split('T').first;
        await HiveService.writeDailyNote(dateKey, text);
      }

      // 2. Process Z Report (Vision + Text)
      final result = await ZReportProcessor.processZReport(text, imageFile: _selectedImage);
      
      // 3. Trigger Smart Memory Check (Fire & Forget or Await?)
      // We can await it to ensure it runs, but don't block UI too long.
      // Let's await it as it shouldn't be too slow unless it calls API (which it does if 7 days).
      // Maybe run unawaited or just await. User said "every Sunday night", so it's rare.
      await SmartMemoryService.checkForWeeklySummary();

      if (!mounted) return;
      
      // Reset state
      _controller.clear();
      setState(() => _selectedImage = null);
      
      _showSuccessDialog(result);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Analysis failed: $e'),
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
        final theme = Theme.of(ctx);
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('🤖 Z Report'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sentiment + summary
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _sentimentColor(result.sentiment, theme.colorScheme),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          _sentimentEmoji(result.sentiment),
                          style: const TextStyle(fontSize: 22),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            result.summary.isNotEmpty
                                ? result.summary
                                : 'Analysis complete.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    if (result.advice.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Text(
                        '💡 Advice:',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        result.advice,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Auto-logged items
              if (result.savedTitles.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Auto-logged:',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                ...result.savedTitles.map(
                  (t) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 18, color: theme.colorScheme.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t)),
                      ],
                    ),
                  ),
                ),
              ],

              // Habits detected
              if (result.habitsDetected.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text('Habits detected:',
                    style: theme.textTheme.labelLarge
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: result.habitsDetected
                      .map((h) => Chip(
                            label: Text(h,
                                style: const TextStyle(fontSize: 12)),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Got it'),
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

  Color _sentimentColor(String sentiment, ColorScheme cs) {
    switch (sentiment) {
      case 'positive':
        return cs.primaryContainer;
      case 'negative':
        return cs.errorContainer;
      default:
        return cs.secondaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Journal / Z Report')),
      floatingActionButton: FloatingActionButton(
        onPressed: _isListening ? _stopListening : _startListening,
        backgroundColor:
            _isListening ? Colors.red : theme.colorScheme.primaryContainer,
        child: Icon(
          _isListening ? Icons.stop : Icons.mic,
          color: _isListening
              ? Colors.white
              : theme.colorScheme.onPrimaryContainer,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'How was your day?',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Mention movies, books, or games and they will be auto-logged.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 12),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: InputDecoration(
                          hintText:
                              'e.g. I watched Inception today... (Attach a photo if you like!)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                              child: Image.file(
                                _selectedImage!,
                                height: 100,
                                width: 100,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: () => setState(() => _selectedImage = null),
                                child: Container(
                                  color: Colors.black54,
                                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.photo_library),
                          tooltip: 'Gallery',
                          onPressed: () => _pickImage(ImageSource.gallery),
                        ),
                        IconButton(
                          icon: const Icon(Icons.camera_alt),
                          tooltip: 'Camera',
                          onPressed: () => _pickImage(ImageSource.camera),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _analyze,
              icon: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(_loading ? 'Analyzing…' : 'Analyze & Auto-Log'),
            ),
          ],
        ),
      ),
    );
  }
}
