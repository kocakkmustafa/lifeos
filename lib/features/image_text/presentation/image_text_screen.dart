/// L2-065 — read the text of a picked photo, crop it, fix it, then use it.
///
/// Nothing is saved here: "Use this text" gives the corrected text back to
/// the screen that opened this one (the journal entry field), where the
/// person still decides. The photo is read on the phone and let go when
/// this screen goes ([ImageTextSession]).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';
import 'package:lifeos/features/image_text/domain/image_text_session.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Opens the screen; the corrected text, or null when the person left
/// without using it.
Future<String?> openImageTextScreen(BuildContext context) => Navigator.of(
  context,
).push<String>(MaterialPageRoute(builder: (_) => const ImageTextScreen()));

class ImageTextScreen extends ConsumerStatefulWidget {
  const ImageTextScreen({super.key});

  @override
  ConsumerState<ImageTextScreen> createState() => _ImageTextScreenState();
}

enum _Phase { idle, picking, reading, read, nothing, failed, unavailable }

class _ImageTextScreenState extends ConsumerState<ImageTextScreen> {
  late final ImageTextSession _session = ref.read(
    imageTextSessionFactoryProvider,
  )();
  _Phase _phase = _Phase.idle;
  final List<TextEditingController> _lines = [];
  Size? _imageSize;
  ImageStream? _stream;
  ImageStreamListener? _listener;
  Offset? _dragFrom;
  Offset? _dragTo;
  ImageTextCrop _crop = ImageTextCrop.whole;
  bool _cropping = false;

  @override
  void initState() {
    super.initState();
    ScopeService.changes.addListener(_ownerMayHaveChanged);
    BackupLifecycle.changes.addListener(_ownerMayHaveChanged);
  }

  void _ownerMayHaveChanged() {
    if (_session.photoPath != null && !_session.stillOwned) _letGo();
  }

  /// Another account, or a wipe: photo and text go at once.
  void _letGo() {
    _evict();
    unawaited(_session.release());
    if (!mounted) return;
    setState(() {
      _clearLines();
      _phase = _Phase.idle;
    });
  }

  @override
  void dispose() {
    ScopeService.changes.removeListener(_ownerMayHaveChanged);
    BackupLifecycle.changes.removeListener(_ownerMayHaveChanged);
    _stopImage();
    for (final c in _lines) {
      c.dispose();
    }
    _evict();
    unawaited(_session.close());
    super.dispose();
  }

  /// The decoded photo leaves the image cache with the file.
  String? _shown;
  void _evict() {
    final path = _shown;
    _shown = null;
    if (path != null) unawaited(FileImage(File(path)).evict());
  }

  void _stopImage() {
    final l = _listener;
    if (l != null) _stream?.removeListener(l);
    _stream = null;
    _listener = null;
  }

  void _watchImageSize(String path) {
    _stopImage();
    _evict();
    _shown = path;
    _imageSize = null;
    final stream = FileImage(File(path)).resolve(ImageConfiguration.empty);
    final listener = ImageStreamListener((info, _) {
      if (!mounted || _session.photoPath != path) return;
      setState(() {
        _imageSize = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
      });
    }, onError: (_, _) {});
    stream.addListener(listener);
    _stream = stream;
    _listener = listener;
  }

  Future<void> _pick({required bool gallery}) async {
    if (_phase == _Phase.picking || _phase == _Phase.reading) return;
    setState(() => _phase = _Phase.picking);
    final r = await _session.pick(gallery: gallery);
    if (!mounted) return;
    switch (r) {
      case ImageTextPick.picked:
        _crop = ImageTextCrop.whole;
        _dragFrom = _dragTo = null;
        _watchImageSize(_session.photoPath!);
        await _read();
      case ImageTextPick.unavailable:
        setState(() => _phase = _Phase.unavailable);
      case ImageTextPick.cancelled:
      case ImageTextPick.dropped:
        // The photo before was let go when the picker opened.
        _evict();
        setState(() {
          _clearLines();
          _phase = _Phase.idle;
        });
    }
  }

  Future<void> _read() async {
    setState(() => _phase = _Phase.reading);
    final r = await _session.read(crop: _crop);
    if (!mounted) return;
    if (r == null) {
      setState(() {
        _clearLines();
        _phase = _Phase.idle;
      });
      return;
    }
    setState(() {
      _clearLines();
      switch (r) {
        case ImageTextRead(:final lines):
          for (final l in lines) {
            if (l.trim().isNotEmpty) _lines.add(TextEditingController(text: l));
          }
          _phase = _lines.isEmpty ? _Phase.nothing : _Phase.read;
        case ImageTextUnavailable():
          _phase = _Phase.unavailable;
        case ImageTextFailed():
          _phase = _Phase.failed;
      }
    });
  }

  void _clearLines() {
    for (final c in _lines) {
      c.dispose();
    }
    _lines.clear();
  }

  void _use() {
    // Another account meanwhile: its text never lands in this account.
    if (!_session.stillOwned) {
      _letGo();
      return;
    }
    final text = keptText(_lines.map((c) => c.text));
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final busy = _phase == _Phase.picking || _phase == _Phase.reading;
    final available = _session.available && _phase != _Phase.unavailable;
    // Letters this phone does not know: no photo is asked for, because the
    // answer would be made up.
    final otherLetters =
        _session.latinOnly &&
        !kLatinLetterLanguages.contains(
          Localizations.localeOf(context).languageCode,
        );
    final hasPhoto = _session.photoPath != null;
    final anyFigure = _lines.any((c) => figuresIn(c.text).isNotEmpty);
    return Scaffold(
      backgroundColor: palette.bgPrimary,
      appBar: AppBar(
        title: Text(l10n.imageTextTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: _cropping ? const NeverScrollableScrollPhysics() : null,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (available && !otherLetters || hasPhoto) ...[
                Text(
                  l10n.imageTextIntro,
                  style: TextStyle(color: palette.inkSecondary, fontSize: 14),
                ),
                const SizedBox(height: 16),
              ],
              if (!available)
                Text(
                  l10n.imageTextUnavailable,
                  key: const Key('imageText.unavailable'),
                  style: TextStyle(color: palette.inkPrimary, fontSize: 15),
                )
              else if (otherLetters)
                Text(
                  l10n.imageTextOtherLetters,
                  key: const Key('imageText.otherLetters'),
                  style: TextStyle(color: palette.inkPrimary, fontSize: 15),
                )
              else ...[
                if (_session.latinOnly) ...[
                  Text(
                    l10n.imageTextLatinOnly,
                    key: const Key('imageText.latinOnly'),
                    style: TextStyle(color: palette.inkSecondary, fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('imageText.gallery'),
                      onPressed: busy ? null : () => _pick(gallery: true),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l10n.imageTextFromGallery),
                    ),
                    OutlinedButton.icon(
                      key: const Key('imageText.camera'),
                      onPressed: busy ? null : () => _pick(gallery: false),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l10n.imageTextFromCamera),
                    ),
                  ],
                ),
                if (hasPhoto) ...[
                  const SizedBox(height: 16),
                  _photo(context),
                  const SizedBox(height: 8),
                  Text(
                    l10n.imageTextCropHint,
                    style: TextStyle(color: palette.inkTertiary, fontSize: 13),
                  ),
                  Wrap(
                    spacing: 12,
                    children: [
                      TextButton(
                        key: const Key('imageText.readPart'),
                        onPressed: busy || _crop.isWhole ? null : _read,
                        child: Text(l10n.imageTextReadPart),
                      ),
                      TextButton(
                        key: const Key('imageText.whole'),
                        onPressed: busy || _crop.isWhole
                            ? null
                            : () {
                                setState(() {
                                  _crop = ImageTextCrop.whole;
                                  _dragFrom = _dragTo = null;
                                });
                                unawaited(_read());
                              },
                        child: Text(l10n.imageTextWholePhoto),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                if (busy) const Center(child: CircularProgressIndicator()),
                if (_phase == _Phase.nothing)
                  Text(
                    l10n.imageTextNothingFound,
                    key: const Key('imageText.nothing'),
                  ),
                if (_phase == _Phase.failed)
                  Text(
                    l10n.imageTextFailed,
                    key: const Key('imageText.failed'),
                  ),
                if (_phase == _Phase.read) ...[
                  if (anyFigure)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        l10n.imageTextCheckFigures,
                        key: const Key('imageText.checkFigures'),
                        style: TextStyle(color: palette.warning, fontSize: 13),
                      ),
                    ),
                  for (var i = 0; i < _lines.length; i++) _line(context, i),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    key: const Key('imageText.use'),
                    onPressed: _use,
                    child: Text(l10n.imageTextUse),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _line(BuildContext context, int i) {
    final palette = LifePalette.of(context);
    final c = _lines[i];
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: c,
        builder: (context, value, _) {
          final marked = figuresIn(value.text).isNotEmpty;
          return TextField(
            key: Key('imageText.line.$i'),
            controller: c,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: marked
                  ? Icon(
                      Icons.pin_outlined,
                      key: Key('imageText.figure.$i'),
                      color: palette.warning,
                      size: 18,
                    )
                  : null,
              border: const OutlineInputBorder(),
            ),
          );
        },
      ),
    );
  }

  Widget _photo(BuildContext context) {
    final palette = LifePalette.of(context);
    final path = _session.photoPath!;
    final size = _imageSize;
    final image = Image.file(
      File(path),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) =>
          Icon(Icons.image_outlined, size: 64, color: palette.inkTertiary),
    );
    if (size == null) {
      return SizedBox(height: 240, child: Center(child: image));
    }
    final from = _dragFrom, to = _dragTo;
    return SizedBox(
      height: 320,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: size.width,
          height: size.height,
          // Raw pointer events: the page does not scroll while a part is
          // marked (a drag over the photo would otherwise scroll it).
          child: Listener(
            key: const Key('imageText.cropArea'),
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => setState(() {
              _cropping = true;
              _dragFrom = e.localPosition;
              _dragTo = e.localPosition;
            }),
            onPointerMove: (e) => setState(() => _dragTo = e.localPosition),
            onPointerCancel: (_) => setState(() {
              _cropping = false;
              _dragFrom = _dragTo = null;
              _crop = ImageTextCrop.whole;
            }),
            onPointerUp: (_) {
              final a = _dragFrom, b = _dragTo;
              final crop = a == null || b == null
                  ? null
                  : ImageTextCrop.between(
                      a.dx / size.width,
                      a.dy / size.height,
                      b.dx / size.width,
                      b.dy / size.height,
                    );
              setState(() {
                _cropping = false;
                if (crop == null) {
                  _dragFrom = _dragTo = null;
                  _crop = ImageTextCrop.whole;
                } else {
                  _crop = crop;
                }
              });
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                image,
                if (from != null && to != null)
                  Positioned.fromRect(
                    rect: Rect.fromPoints(from, to),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: palette.accent,
                          width: size.shortestSide / 150 + 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
