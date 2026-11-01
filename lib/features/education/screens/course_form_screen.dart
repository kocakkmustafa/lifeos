import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/education/courses/new` ve `/education/courses/:id/edit` — Kurs
/// ekle/düzenle formu (v2 L8.2). `asset_form_screen.dart` stilini taşır
/// (ChoiceChip tür seçimi, InkWell+InputDecorator tarih seçici).
///
/// v2 L-045: `/education/books` "kitap ekle" akışı da buraya gelir
/// (`?type=book` → [initialType]). Ayrı bir kitap formu/deposu yoktur.
class CourseFormScreen extends ConsumerStatefulWidget {
  final String? courseId;

  /// Yeni kayıtta ön-seçili tür (`school` / `online` / `book` / `self_study`).
  /// Düzenlemede yok sayılır — orada tür kaydın kendisinden gelir.
  final String? initialType;

  const CourseFormScreen({super.key, this.courseId, this.initialType});

  @override
  ConsumerState<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends ConsumerState<CourseFormScreen> {
  final _nameCtrl = TextEditingController();
  final _platformCtrl = TextEditingController();
  final _certificateUrlCtrl = TextEditingController();

  static const _types = ['school', 'online', 'book', 'self_study'];

  late String _type;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  double _progressPct = 0.0;
  bool _initialized = false;
  bool _saving = false;
  bool _showValidation = false;

  bool get _isEdit => widget.courseId != null;

  /// Kitap akışından gelindiyse başlık/etiketler kitap dilinde olur.
  bool get _isBookFlow => !_isEdit && widget.initialType == 'book';

  @override
  void initState() {
    super.initState();
    // Bilinmeyen bir tür query'den gelirse sessizce `online`'a düşülür —
    // tanınmayan değer tabloya YAZILMAZ (`_typeLabel` de onu çizemezdi).
    final requested = widget.initialType;
    _type = (requested != null && _types.contains(requested))
        ? requested
        : 'online';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _platformCtrl.dispose();
    _certificateUrlCtrl.dispose();
    super.dispose();
  }

  void _prefill(CourseData course) {
    _nameCtrl.text = course.name;
    _type = course.type;
    _platformCtrl.text = course.platform ?? '';
    _startDate = DateTime.tryParse(course.startDate) ?? DateTime.now();
    _endDate = course.endDate != null
        ? DateTime.tryParse(course.endDate!)
        : null;
    _progressPct = course.progressPct.clamp(0.0, 100.0);
    _certificateUrlCtrl.text = course.certificateUrl ?? '';
  }

  bool get _certificateUrlValid {
    final text = _certificateUrlCtrl.text.trim();
    if (text.isEmpty) return true;
    final uri = Uri.tryParse(text);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Bitiş tarihi opsiyoneldir; verilmişse başlangıçtan ÖNCE olamaz.
  bool get _endDateValid => _endDate == null || !_endDate!.isBefore(_startDate);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isEdit && !_initialized) {
      final detailAsync = ref.watch(courseDetailProvider(widget.courseId!));
      return detailAsync.when(
        loading: () => LifePageScaffold(
          topBar: LifeTopBar(leftLabel: l10n.courseFormEditTitle),
          child: Center(
            child: CircularProgressIndicator(
              color: LifePalette.of(context).accent,
            ),
          ),
        ),
        error: (e, _) => LifePageScaffold(
          topBar: LifeTopBar(leftLabel: l10n.courseFormEditTitle),
          child: Center(
            child: Text(
              '—',
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
        ),
        data: (detail) {
          if (detail != null) {
            _prefill(detail);
            _initialized = true;
          }
          return _buildForm(context, l10n);
        },
      );
    }

    return _buildForm(context, l10n);
  }

  Widget _buildForm(BuildContext context, AppLocalizations l10n) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _isEdit
            ? (_initialized && _type == 'book'
                  ? l10n.booksEditTitle
                  : l10n.courseFormEditTitle)
            : (_isBookFlow ? l10n.booksAddCta : l10n.courseFormAddTitle),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              labelText: l10n.courseFormFieldName,
              errorText: _showValidation && _nameCtrl.text.trim().isEmpty
                  ? l10n.courseFormValidationNameRequired
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _types)
                ChoiceChip(
                  label: Text(_typeLabel(l10n, t)),
                  selected: _type == t,
                  onSelected: (_) => setState(() => _type = t),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _platformCtrl,
            decoration: InputDecoration(
              labelText: l10n.courseFormFieldPlatform,
            ),
          ),
          const SizedBox(height: 12),
          _datePickerField(
            context,
            label: l10n.courseFormFieldStartDate,
            value: _startDate,
            onPicked: (d) => setState(() => _startDate = d),
          ),
          const SizedBox(height: 12),
          _datePickerField(
            context,
            label: l10n.courseFormFieldEndDate,
            value: _endDate,
            onPicked: (d) => setState(() => _endDate = d),
            errorText: _showValidation && !_endDateValid
                ? l10n.courseFormValidationEndDate
                : null,
          ),
          const SizedBox(height: LifeTokens.space5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.courseFormFieldProgress,
                style: LifeType.caption(context).copyWith(
                  color: LifePalette.of(context).inkSecondary,
                  fontSize: 13,
                ),
              ),
              Text(
                l10n.coursesProgressPct(_progressPct.round()),
                style: LifeType.numCaption(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          Slider(
            value: _progressPct,
            min: 0,
            max: 100,
            divisions: 100,
            activeColor: LifePalette.of(context).accent,
            inactiveColor: LifePalette.of(context).line,
            onChanged: (v) => setState(() => _progressPct = v),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _certificateUrlCtrl,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              labelText: l10n.courseFormFieldCertificateUrl,
              errorText: _showValidation && !_certificateUrlValid
                  ? l10n.courseFormValidationCertificateUrl
                  : null,
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          LifeButton(
            label: l10n.courseFormSave,
            onPressed: _saving ? null : () => _handleSave(context, l10n),
          ),
        ],
      ),
    );
  }

  Widget _datePickerField(
    BuildContext context, {
    required String label,
    required DateTime? value,
    required ValueChanged<DateTime> onPicked,
    String? errorText,
  }) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(now.year - 20),
          lastDate: DateTime(now.year + 20),
        );
        if (picked != null) onPicked(picked);
      },
      child: InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: errorText),
        child: Text(
          value != null ? _fmtDate(value) : '—',
          style: LifeType.body(context).copyWith(fontSize: 14),
        ),
      ),
    );
  }

  Future<void> _handleSave(BuildContext context, AppLocalizations l10n) async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty || !_certificateUrlValid || !_endDateValid) {
      setState(() => _showValidation = true);
      return;
    }
    setState(() => _saving = true);

    final repo = ref.read(coursesRepositoryProvider);
    final platform = _platformCtrl.text.trim();
    final certificateUrl = _certificateUrlCtrl.text.trim();

    await repo.upsertCourse(
      id: widget.courseId,
      name: name,
      type: _type,
      platform: platform.isEmpty ? null : platform,
      startDate: _fmtDate(_startDate),
      endDate: _endDate != null ? _fmtDate(_endDate!) : null,
      progressPct: _progressPct,
      certificateUrl: certificateUrl.isEmpty ? null : certificateUrl,
    );

    ref.invalidate(coursesListProvider);
    if (widget.courseId != null) {
      ref.invalidate(courseDetailProvider(widget.courseId!));
    }

    if (!context.mounted) return;
    if (widget.courseId == null) {
      context.pushReplacement(_listRouteAfterCreate);
    } else {
      context.pop();
    }
  }

  /// Kaydedilen kaydın GERÇEKTEN göründüğü listeye dönülür.
  /// Kitap akışından girip türü değiştiren kullanıcı filtreli listeye
  /// dönseydi kaydını orada bulamazdı ("kaydettim ama yok") — o durumda
  /// filtresiz kurs listesine dönülür.
  String get _listRouteAfterCreate =>
      (widget.initialType == 'book' && _type == 'book')
      ? '/education/books'
      : '/education/courses';

  static String _typeLabel(AppLocalizations l10n, String type) =>
      switch (type) {
        'school' => l10n.courseTypeSchool,
        'online' => l10n.courseTypeOnline,
        'book' => l10n.courseTypeBook,
        // AI/Pomodoro yoluyla açılan kurslar bu türle gelir; eskiden
        // tanınmadığı için listede yanlışlıkla "Online kurs" yazıyordu.
        'self_study' => l10n.courseTypeSelfStudy,
        _ => l10n.courseTypeOnline,
      };

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
