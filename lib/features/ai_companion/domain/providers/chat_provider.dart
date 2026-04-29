import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/gemini_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/ai_companion/domain/models/chat_message.dart';

final chatProvider =
    StateNotifierProvider<ChatProvider, ChatState>((ref) {
  return ChatProvider();
});

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatProvider extends StateNotifier<ChatState> {
  static const String _chatHistoryBox = 'ai_chat_history';
  static const int _maxHistoryLength = 100;

  ChatProvider() : super(const ChatState()) {
    _initializeChat();
  }

  void _initializeChat() {
    final messages = _loadChatHistory();
    if (messages.isEmpty) {
      // Add welcome message
      final welcomeMsg = ChatMessage.assistant(
        content:
            'Merhaba! Ben senin kisisel yasam asistaninim. '
            'Saglik, finans, egitim veya yasam hedeflerin hakkinda konusabiliriz.',
      );
      state = state.copyWith(messages: [welcomeMsg]);
      _saveChatHistory([welcomeMsg]);
    } else {
      state = state.copyWith(messages: messages);
    }
  }

  /// Send a user message and get AI response
  Future<void> sendMessage(String userText) async {
    final trimmed = userText.trim();
    if (trimmed.isEmpty) return;

    // Add user message
    final userMsg = ChatMessage.user(content: trimmed);
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      error: null,
    );
    _saveChatHistory(state.messages);

    try {
      // Determine which AI method to use based on keywords
      String aiResponse;

      if (_isQuickAction(trimmed)) {
        aiResponse = await _handleQuickAction(trimmed);
      } else {
        aiResponse = await _handleGeneralQuery(trimmed);
      }

      // Add assistant message
      final assistantMsg = ChatMessage.assistant(content: aiResponse);
      state = state.copyWith(
        messages: [...state.messages, assistantMsg],
        isLoading: false,
      );
      _saveChatHistory(state.messages);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );

      // Add error message
      final errorMsg = ChatMessage.assistant(
        content:
            'Üzgünüm, bir hata oluştu. Lütfen daha sonra tekrar deneyin.',
      );
      state = state.copyWith(
        messages: [...state.messages, errorMsg],
      );
      _saveChatHistory(state.messages);
    }
  }

  bool _isQuickAction(String text) {
    const actions = [
      'günlük özet',
      'gunluk ozet',
      'sağlık analizi',
      'saglik analizi',
      'bütçe durumu',
      'butce durumu',
      'hedef takibi',
      'hedef takip',
    ];
    return actions.any((action) => text.toLowerCase().contains(action));
  }

  Future<String> _handleQuickAction(String userText) async {
    final lowerText = userText.toLowerCase();

    if (lowerText.contains('günlük') || lowerText.contains('gunluk')) {
      return _getDailySummary();
    } else if (lowerText.contains('sağlık') || lowerText.contains('saglik')) {
      return _getHealthAnalysis();
    } else if (lowerText.contains('bütçe') || lowerText.contains('butce')) {
      return _getBudgetStatus();
    } else if (lowerText.contains('hedef')) {
      return _getGoalTracking();
    }

    return await _handleGeneralQuery(userText);
  }

  Future<String> _getDailySummary() async {
    try {
      // Load today's daily notes
      final allNotes = HiveService.readDailyNotes();
      final today = DateTime.now().toIso8601String().split('T').first;
      final todayNotes = allNotes.where((n) {
        final date = n['dateKey'] as String?;
        return date == today;
      }).toList();

      if (todayNotes.isEmpty) {
        return 'Bugün henüz bir kayıt yok. Bilgilendirme verebilmek için '
            'gün içinde neler yaptığınızı bana anlatabilirsiniz.';
      }

      // Generate insight from daily logs
      final noteContent = todayNotes
          .map((n) => n['note'] as String? ?? '')
          .where((n) => n.isNotEmpty)
          .join(' ');

      final metrics = await GeminiService.analyzeInputForMetrics(noteContent);
      final insight = await GeminiService.generateDailyInsight(metrics, {});

      return insight;
    } catch (e) {
      return 'Bugünün özeti şu an hazırlanamadı. Lütfen daha sonra deneyin.';
    }
  }

  Future<String> _getHealthAnalysis() async {
    try {
      final allNotes = HiveService.readDailyNotes();
      if (allNotes.isEmpty) {
        return 'Sağlık analizi yapabilmek için daha fazla veri gerekiyor. '
            'Lütfen gün içinde sağlık ilgili bilgilerinizi benimle paylaşın.';
      }

      // Compile recent health-related notes
      final recentNotes = allNotes.take(7).toList();
      final healthText = recentNotes
          .map((n) => n['note'] as String? ?? '')
          .where((n) => n.isNotEmpty)
          .join(' ');

      final analysis = await GeminiService.analyzeInputForMetrics(healthText);

      if (analysis.isEmpty) {
        return 'Sağlık verileriniz analiz edildi ancak açık tavsiye '
            'bulunmamaktadır. Daha ayrıntılı bilgi paylaşabilirsiniz.';
      }

      return 'Sağlık analizi tamamlandı. Toplam ${analysis.length} '
          'ölçülebilir metrik tespit edildi.';
    } catch (e) {
      return 'Sağlık analizi şu an yapılamıyor. Lütfen daha sonra deneyin.';
    }
  }

  Future<String> _getBudgetStatus() async {
    return 'Bütçe takibi şu an aktif değildir. '
        'Finansal hedefleriniz hakkında konuşmak isterseniz '
        'bana finansal durumunuzu anlatabilirsiniz.';
  }

  Future<String> _getGoalTracking() async {
    return 'Hedef takibi özellikleri yakında aktif olacaktır. '
        'Şimdiye kadar belirlediğiniz hedefler hakkında konuşabiliriz.';
  }

  Future<String> _handleGeneralQuery(String userText) async {
    try {
      // Use analyzeInputForMetrics for metric-related queries
      // and return a natural response
      final metrics = await GeminiService.analyzeInputForMetrics(userText);

      if (metrics.isNotEmpty) {
        final summary = metrics
            .map((m) =>
                '${m['label'] ?? 'Item'}: ${m['value'] ?? 0} ${m['unit'] ?? ''}')
            .join(', ');
        return 'Anladığım kadarıyla: $summary. '
            'Bu bilgileri kaydettim ve takip etmeme yardımcı olacak.';
      } else {
        // Fallback to a friendly response
        return 'İlginç! Benimle bu konuda daha fazla detay paylaşır mısınız? '
            'Hayatınızın farklı alanlarında sizi desteklemek için buradayım.';
      }
    } catch (e) {
      return 'Sorununuzu işleyemedim. Lütfen daha açık bir şekilde '
          'açıklayabilir misiniz?';
    }
  }

  /// Load chat history from Hive
  List<ChatMessage> _loadChatHistory() {
    try {
      final rawData = HiveService.readBox(_chatHistoryBox) as List?;
      if (rawData == null || rawData.isEmpty) return [];

      return rawData
          .whereType<Map<dynamic, dynamic>>()
          .map((item) {
            final map = Map<String, dynamic>.from(item);
            return ChatMessage.fromMap(map);
          })
          .toList()
          .cast<ChatMessage>();
    } catch (e) {
      debugPrint('Failed to load chat history: $e');
      return [];
    }
  }

  /// Save chat history to Hive
  Future<void> _saveChatHistory(List<ChatMessage> messages) async {
    try {
      // Keep only the last N messages
      final toSave = messages.length > _maxHistoryLength
          ? messages.sublist(messages.length - _maxHistoryLength)
          : messages;

      final data = toSave.map((msg) => msg.toMap()).toList();
      await HiveService.writeBox(_chatHistoryBox, data);
    } catch (e) {
      debugPrint('Failed to save chat history: $e');
    }
  }

  void clearHistory() {
    state = state.copyWith(
      messages: [
        ChatMessage.assistant(
          content:
              'Merhaba! Ben senin kisisel yasam asistaninim. '
              'Saglik, finans, egitim veya yasam hedeflerin hakkinda konusabiliriz.',
        )
      ],
    );
    _saveChatHistory(state.messages);
  }
}
