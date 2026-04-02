import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Daily 5-minute debrief screen (Z-Raporu).
///
/// Users can record a voice memo or type a short daily summary.
/// The system extracts relevant data into Health, Finance, Education, and Life
/// modules automatically.
class ZRaporuScreen extends StatefulWidget {
  const ZRaporuScreen({super.key});

  @override
  State<ZRaporuScreen> createState() => _ZRaporuScreenState();
}

class _ZRaporuScreenState extends State<ZRaporuScreen>
    with SingleTickerProviderStateMixin {
  final _textController = TextEditingController();
  bool _isRecording = false;
  late AnimationController _pulseController;

  static const _modules = <_Module>[
    _Module('Saglik', Icons.favorite_rounded, GlassTheme.healthColor),
    _Module('Finans', Icons.account_balance_wallet_rounded, GlassTheme.financeColor),
    _Module('Egitim', Icons.school_rounded, GlassTheme.educationColor),
    _Module('Yasam', Icons.self_improvement_rounded, GlassTheme.lifeColor),
  ];

  // Mock previous reports
  static final _previousReports = [
    _Report('1 Nisan 2026', 'Sabah kosusunu tamamladim, 5km. Oglen toplanti vardi...', ['Saglik', 'Yasam']),
    _Report('31 Mart 2026', 'Butce kontrolu yaptim. Kitap okumaya devam ettim...', ['Finans', 'Egitim']),
    _Report('30 Mart 2026', 'Yoga ve meditasyon. Yeni proje planlama...', ['Saglik', 'Yasam']),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleRecording() {
    setState(() {
      _isRecording = !_isRecording;
      if (_isRecording) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.reset();
      }
    });
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rapor gonderme yakinda aktif olacak')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: GlassTheme.backgroundGradient,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text('Gunluk Z-Raporu', style: GlassTheme.headingMedium),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              Text(
                '5 dakikada gununu ozetle',
                style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textSecondary),
              ),
              const SizedBox(height: 32),

              // ── Voice recording button ──
              _buildRecordButton(),
              const SizedBox(height: 8),
              Text(
                _isRecording ? 'Kayit yapiliyor...' : 'Konusmak icin basin',
                style: GlassTheme.bodySmall,
              ),
              const SizedBox(height: 24),

              // ── Waveform placeholder ──
              if (_isRecording) _buildWaveformPlaceholder(),
              if (_isRecording) const SizedBox(height: 24),

              // ── Or type ──
              Container(
                decoration: GlassTheme.cardDecoration(),
                padding: const EdgeInsets.all(4),
                child: TextField(
                  controller: _textController,
                  maxLines: 4,
                  style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Veya buraya yazin...',
                    hintStyle: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textTertiary),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ── Module chips ──
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Cikarilacak alanlar', style: GlassTheme.label),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: _modules.map((m) => _buildModuleChip(m)).toList(),
              ),
              const SizedBox(height: 28),

              // ── Submit button ──
              SizedBox(
                width: double.infinity,
                height: 52,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: GlassTheme.primaryGradient),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      'Raporumu Gonder',
                      style: GlassTheme.headingSmall.copyWith(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 36),

              // ── Previous reports ──
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Onceki Raporlar', style: GlassTheme.headingSmall),
              ),
              const SizedBox(height: 12),
              ..._previousReports.map(_buildReportCard),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecordButton() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = _isRecording ? 1.0 + _pulseController.value * 0.12 : 1.0;
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: GestureDetector(
        onTap: _toggleRecording,
        child: Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: _isRecording ? GlassTheme.warmGradient : GlassTheme.primaryGradient,
            ),
            boxShadow: [
              BoxShadow(
                color: (_isRecording ? GlassTheme.secondary : GlassTheme.primary)
                    .withValues(alpha: 0.35),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Icon(
            _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
            size: 40,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildWaveformPlaceholder() {
    return Container(
      height: 48,
      decoration: GlassTheme.cardDecoration(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(24, (i) {
          // Fake waveform bars
          final h = 8.0 + (i % 5) * 6.0;
          return Container(
            width: 3,
            height: h,
            decoration: BoxDecoration(
              color: GlassTheme.primary.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildModuleChip(_Module m) {
    return Chip(
      avatar: Icon(m.icon, size: 16, color: m.color),
      label: Text(m.name, style: GlassTheme.bodySmall.copyWith(color: GlassTheme.textPrimary)),
      backgroundColor: m.color.withValues(alpha: 0.15),
      side: BorderSide(color: m.color.withValues(alpha: 0.3)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }

  Widget _buildReportCard(_Report r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: GlassTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_rounded, size: 14, color: GlassTheme.textTertiary),
              const SizedBox(width: 6),
              Text(r.date, style: GlassTheme.bodySmall.copyWith(color: GlassTheme.textSecondary)),
              const Spacer(),
              ...r.domains.map((d) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _domainColor(d),
                      ),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            r.summary,
            style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textPrimary),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Color _domainColor(String d) {
    switch (d) {
      case 'Saglik':
        return GlassTheme.healthColor;
      case 'Finans':
        return GlassTheme.financeColor;
      case 'Egitim':
        return GlassTheme.educationColor;
      default:
        return GlassTheme.lifeColor;
    }
  }
}

class _Module {
  final String name;
  final IconData icon;
  final Color color;
  const _Module(this.name, this.icon, this.color);
}

class _Report {
  final String date;
  final String summary;
  final List<String> domains;
  const _Report(this.date, this.summary, this.domains);
}
