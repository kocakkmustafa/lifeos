import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/today/presentation/widgets/ai_confirmation_sheet.dart';

/// Quick AI journal entry screen.
///
/// User types text → AI parses → confirm if needed → apply to DB.
/// Accessible from Today screen or as a floating action.
class AiJournalEntryScreen extends ConsumerStatefulWidget {
  const AiJournalEntryScreen({super.key});

  @override
  ConsumerState<AiJournalEntryScreen> createState() =>
      _AiJournalEntryScreenState();
}

class _AiJournalEntryScreenState extends ConsumerState<AiJournalEntryScreen> {
  final _controller = TextEditingController();
  bool _isProcessing = false;
  String? _statusMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    // Plus gate: AI parsing of free-text journal entries. Manual structured
    // entry stays free for everyone.
    if (!ref
        .read(premiumServiceProvider)
        .hasAccess(PremiumFeature.aiJournalAnalysis)) {
      await showPaywall(context, contextLabel: 'AI Journal');
      return;
    }

    setState(() {
      _isProcessing = true;
      _statusMessage = 'Analyzing…';
    });

    try {
      final input = AiInput(
        sourceType: 'text',
        rawText: text,
        createdAt: DateTime.now(),
        localId: const Uuid().v4(),
      );

      // 1. Parse via AI
      final parseService = ref.read(aiParseServiceProvider);
      final result = await parseService.parse(input);

      if (!mounted) return;

      // 2. Confirm if needed
      bool approved = true;
      if (result.needsConfirmation) {
        approved = await AiConfirmationSheet.show(context, result);
      }

      if (!approved || !mounted) {
        setState(() {
          _isProcessing = false;
          _statusMessage = 'Cancelled.';
        });
        return;
      }

      // 3. Apply
      setState(() => _statusMessage = 'Applying…');
      final applyService = ref.read(aiEntryApplyServiceProvider);
      final count = await applyService.apply(result);

      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _statusMessage = '✅ Applied $count action${count != 1 ? 's' : ''}';
      });

      _controller.clear();

      // Auto-dismiss after success
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context).pop();
      });
    } on AiParseException catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage = '⚠️ ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _statusMessage = '❌ Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        title: const Text('Quick Entry',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Instruction
              Text(
                'Tell me what you did today and I\'ll log it for you.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),

              // Text input
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    decoration: InputDecoration(
                      hintText:
                          'e.g. "Worked out for 45min, ate chicken salad ~500cal, drank 2L water, studied math for 30min"',
                      hintStyle:
                          TextStyle(color: Colors.white.withValues(alpha: 0.2)),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(16),
                    ),
                    enabled: !_isProcessing,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Status
              if (_statusMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      color: _statusMessage!.startsWith('✅')
                          ? const Color(0xFF34A853)
                          : _statusMessage!.startsWith('⚠️') ||
                                  _statusMessage!.startsWith('❌')
                              ? const Color(0xFFA84A3A)
                              : const Color(0xFF8A887F),
                      fontSize: 13,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Submit button
              ElevatedButton(
                onPressed: _isProcessing ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF457AED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  disabledBackgroundColor:
                      const Color(0xFF457AED).withValues(alpha: 0.3),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Color(0xFF8A887F)),
                      )
                    : const Text('Analyze & Log',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
