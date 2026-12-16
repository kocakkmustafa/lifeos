import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// LIFE-240: platformdan bağımsız metin kontrastı denetimi.
///
/// Flutter'ın [textContrastGuideline]ı metin kutusunun 4 px çevresindeki
/// piksellerden TAM renk histogramı çıkarır ve açık/koyu tarafın en sık
/// rengini alır. Zemin degrade (Aurora ışıması) olunca degrade titreşimi
/// (dithering) zemini 100'ü aşkın ayrı renge dağıtır (auth "E-POSTA" etiketi:
/// 136 ayrı renk, en sığı 40 piksel); bu durumda "en sık açık renk", yazı
/// tipi kenar yumuşatmasının ürettiği bir kenar rengi olabilir. Kenar
/// pikselleri platformun yazı tipi rasterleştiricisine bağlıdır (Linux
/// FreeType, macOS CoreText): uzak CI'da (Linux) açık renk `#C1BFD1`
/// (= %80 zemin + %20 metin rengi, yani bir kenar pikseli) seçildi ve 3.79
/// bulundu; aynı ekran macOS'ta geçiyordu.
///
/// Bu denetim aynı gezinmeyi, aynı ölçümü ve AYNI eşikleri (4.5 normal,
/// 3.0 büyük/kalın) kullanır; tek fark histogramın kanal başına 16'lık
/// kovalarla toplanmasıdır. Titreşimle dağılmış zemin tek kovada toplanır,
/// kenar pikselleri zemini geçemez. Kovanın temsilcisi, kovadaki piksellerin
/// ortalaması ile kovanın en sık tam rengi arasından tutucu olanıdır (açık
/// tarafta daha koyusu, koyu tarafta daha açığı); böylece kova içi dağılım
/// eğik olsa da oran ne ortalamaya ne de gerçek en sık renge göre gevşer.
class StableTextContrastGuideline extends MinimumTextContrastGuideline {
  const StableTextContrastGuideline();

  static const int _bucketShift = 4;

  @override
  String get description =>
      'Text contrast should follow WCAG guidelines '
      '(LIFE-240: dithering-stable histogram)';

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    var result = const Evaluation.pass();
    for (final RenderView renderView in tester.binding.renderViews) {
      final layer = renderView.debugLayer! as OffsetLayer;
      final SemanticsNode root =
          renderView.owner!.semanticsOwner!.rootSemanticsNode!;
      late int width;
      late int height;
      final ByteData? byteData = await tester.binding.runAsync<ByteData?>(
        () async {
          final double ratio = 1 / renderView.flutterView.devicePixelRatio;
          final ui.Image image = await layer.toImage(
            renderView.paintBounds,
            pixelRatio: ratio,
          );
          width = image.width;
          height = image.height;
          final ByteData? data = await image.toByteData();
          image.dispose();
          return data;
        },
      );
      result += _evaluateNode(root, byteData!, width, height, renderView);
    }
    return result;
  }

  Evaluation _evaluateNode(
    SemanticsNode node,
    ByteData data,
    int width,
    int height,
    RenderView renderView,
  ) {
    var result = const Evaluation.pass();
    final isDisabled = node.flagsCollection.isEnabled == ui.Tristate.isFalse;
    if (node.isInvisible ||
        node.isMergedIntoParent ||
        node.flagsCollection.isHidden ||
        isDisabled) {
      return result;
    }
    final SemanticsData semantics = node.getSemanticsData();
    final children = <SemanticsNode>[];
    node.visitChildren((child) {
      children.add(child);
      return true;
    });
    for (final child in children) {
      result += _evaluateNode(child, data, width, height, renderView);
    }
    if (shouldSkipNode(semantics)) return result;
    final String text = semantics.label.isEmpty
        ? semantics.value
        : semantics.label;
    for (final element in find.text(text).hitTestable().evaluate()) {
      result += _evaluateElement(
        node,
        element,
        data,
        width,
        height,
        renderView,
      );
    }
    return result;
  }

  Evaluation _evaluateElement(
    SemanticsNode? node,
    Element element,
    ByteData data,
    int width,
    int height,
    RenderView renderView,
  ) {
    final RenderObject? renderBox = element.renderObject;
    if (renderBox is! RenderBox) {
      throw StateError('Unexpected renderObject type: $renderBox');
    }
    final Matrix4 globalTransform = renderBox.getTransformTo(null);
    final Rect paintBoundsWithOffset = MatrixUtils.transformRect(
      globalTransform,
      renderBox.paintBounds.inflate(4.0),
    );
    final rootTransform = Matrix4.identity();
    renderView.applyPaintTransform(renderView.child!, rootTransform);
    rootTransform.multiply(globalTransform);
    final Rect screenBounds = MatrixUtils.transformRect(
      rootTransform,
      renderBox.paintBounds,
    );
    if (node != null) {
      Rect nodeBounds = node.rect;
      SemanticsNode? current = node;
      while (current != null) {
        final Matrix4? transform = current.transform;
        if (transform != null) {
          nodeBounds = MatrixUtils.transformRect(transform, nodeBounds);
        }
        current = current.parent;
      }
      final Rect intersection = nodeBounds.intersect(screenBounds);
      if (intersection.width <= 0 || intersection.height <= 0) {
        return const Evaluation.pass();
      }
    } else if (screenBounds.width <= 0 || screenBounds.height <= 0) {
      return const Evaluation.pass();
    }

    final Widget widget = element.widget;
    final bool isBold;
    final double? fontSize;
    if (widget is Text) {
      final DefaultTextStyle defaultTextStyle = DefaultTextStyle.of(element);
      final TextStyle? style = widget.style;
      final TextStyle effective = style == null || style.inherit
          ? defaultTextStyle.style.merge(style)
          : style;
      isBold = effective.fontWeight == FontWeight.bold;
      fontSize = effective.fontSize;
    } else if (widget is EditableText) {
      isBold = widget.style.fontWeight == FontWeight.bold;
      fontSize = widget.style.fontSize;
    } else {
      throw StateError('Unexpected widget type: ${widget.runtimeType}');
    }

    if (isNodeOffScreen(paintBoundsWithOffset, renderView.flutterView)) {
      return const Evaluation.pass();
    }

    final report = _BucketReport.of(data, paintBoundsWithOffset, width, height);
    if (report == null) return const Evaluation.pass();
    final double ratio = report.ratio;
    final double target = targetContrastRatio(fontSize, bold: isBold);
    if (ratio - target >= -0.01) return const Evaluation.pass();
    return Evaluation.fail(
      '${node ?? element.widget}:\n'
      'Expected contrast ratio of at least $target but found '
      '${ratio.toStringAsFixed(2)} for a font size of $fontSize.\n'
      'The computed colors was:\n'
      'light - ${report.light}, dark - ${report.dark}\n',
    );
  }
}

class _Bucket {
  int count = 0;
  int r = 0;
  int g = 0;
  int b = 0;
  double lightnessSum = 0;
  final Map<int, int> exact = <int, int>{};

  Color get mean => Color.fromARGB(
    255,
    (r / count).round(),
    (g / count).round(),
    (b / count).round(),
  );

  /// Kovadaki en sık TAM renk (Flutter'ın seçeceği gerçek zemin/metin rengi).
  Color get mode {
    final int rgb = exact.entries
        .reduce((a, b) => b.value > a.value ? b : a)
        .key;
    return Color.fromARGB(
      255,
      (rgb >> 16) & 0xFF,
      (rgb >> 8) & 0xFF,
      rgb & 0xFF,
    );
  }

  /// Tutucu temsilci: açık tarafta ortalama ile kova modunun DAHA KOYUSU,
  /// koyu tarafta DAHA AÇIĞI. Böylece oran, kova içindeki dağılım ne olursa
  /// olsun ne ortalamaya ne de kovanın gerçek en sık rengine göre gevşer.
  Color representative({required bool lightSide}) {
    final Color a = mean;
    final Color b = mode;
    final bool aDarker = a.computeLuminance() <= b.computeLuminance();
    return lightSide ? (aDarker ? a : b) : (aDarker ? b : a);
  }
}

class _BucketReport {
  static BucketedContrast? of(
    ByteData data,
    Rect bounds,
    int width,
    int height,
  ) {
    final Rect r = bounds.intersect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    );
    if (r.isEmpty) return null;
    final pixels = <int>[];
    for (var x = r.left.floor(); x < r.right.ceil(); x++) {
      for (var y = r.top.floor(); y < r.bottom.ceil(); y++) {
        pixels.add(data.getUint32((y * width + x) * 4));
      }
    }
    return bucketedContrast(pixels);
  }
}

/// Açık/koyu temsilci renkler ve oranı.
class BucketedContrast {
  final Color light;
  final Color dark;
  const BucketedContrast(this.light, this.dark);

  double get ratio =>
      (light.computeLuminance() + 0.05) / (dark.computeLuminance() + 0.05);
}

/// RGBA (`0xRRGGBBAA`) piksellerden kovalı histogramla açık/koyu temsilci.
/// Testten doğrudan çağrılır (bkz. `stable_text_contrast_guideline_test`).
BucketedContrast? bucketedContrast(Iterable<int> rgbaPixels) {
  const shift = StableTextContrastGuideline._bucketShift;
  final buckets = <int, _Bucket>{};
  var total = 0;
  var lightnessTotal = 0.0;
  for (final rgba in rgbaPixels) {
    final int pr = (rgba >> 24) & 0xFF;
    final int pg = (rgba >> 16) & 0xFF;
    final int pb = (rgba >> 8) & 0xFF;
    final double l = HSLColor.fromColor(
      Color.fromARGB(255, pr, pg, pb),
    ).lightness;
    final int key =
        ((pr >> shift) << 16) | ((pg >> shift) << 8) | (pb >> shift);
    final bucket = buckets.putIfAbsent(key, _Bucket.new);
    bucket
      ..count += 1
      ..r += pr
      ..g += pg
      ..b += pb
      ..lightnessSum += l;
    final int rgb = (pr << 16) | (pg << 8) | pb;
    bucket.exact[rgb] = (bucket.exact[rgb] ?? 0) + 1;
    total += 1;
    lightnessTotal += l;
  }
  if (total == 0) return null;
  final double average = lightnessTotal / total;
  _Bucket? light;
  _Bucket? dark;
  for (final bucket in buckets.values) {
    final double l = bucket.lightnessSum / bucket.count;
    if (l <= average) {
      if (bucket.count > (dark?.count ?? 0)) dark = bucket;
    } else if (bucket.count > (light?.count ?? 0)) {
      light = bucket;
    }
  }
  return BucketedContrast(
    (light ?? dark)!.representative(lightSide: true),
    (dark ?? light)!.representative(lightSide: false),
  );
}

/// Paylaşılan örnek; [textContrastGuideline] yerine kullanılır.
const AccessibilityGuideline stableTextContrastGuideline =
    StableTextContrastGuideline();

/// LIFE-019 (ekranlar-3): [StableTextContrastGuideline] anlam ağacını gezer ve
/// düğüm etiketini `find.text` ile arar. Birleşmiş satırlarda (LifeRow,
/// ListTile, düğme: etiket "başlık\nalt başlık") hiçbir tek Text bu etiketle
/// eşleşmez, yani o satırların yazısı ÖLÇÜLMEZ. Bu denetim anlam ağacına
/// bakmadan ekranda görünen (hit-testable) her [Text]'i aynı kovalı ölçüm ve
/// aynı eşiklerle sınar. Gizli/etkisiz düğüm ayrımı yoktur.
class AllVisibleTextContrastGuideline extends StableTextContrastGuideline {
  const AllVisibleTextContrastGuideline();

  @override
  String get description =>
      'Every visible Text meets WCAG contrast (merged rows included)';

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    var result = const Evaluation.pass();
    for (final RenderView renderView in tester.binding.renderViews) {
      final layer = renderView.debugLayer! as OffsetLayer;
      late int width;
      late int height;
      final ByteData? byteData = await tester.binding.runAsync<ByteData?>(
        () async {
          final double ratio = 1 / renderView.flutterView.devicePixelRatio;
          final ui.Image image = await layer.toImage(
            renderView.paintBounds,
            pixelRatio: ratio,
          );
          width = image.width;
          height = image.height;
          final ByteData? data = await image.toByteData();
          image.dispose();
          return data;
        },
      );
      var olculen = 0;
      for (final element in find.byType(Text).hitTestable().evaluate()) {
        if ((element.widget as Text).data?.trim().isEmpty ?? false) continue;
        olculen++;
        result += _evaluateElement(
          null,
          element,
          byteData!,
          width,
          height,
          renderView,
        );
      }
      // Hiç metin ölçülmeden geçmek sahte güven verir.
      if (olculen == 0) {
        result += const Evaluation.fail(
          'AllVisibleTextContrastGuideline: no visible Text was measured',
        );
      }
    }
    return result;
  }
}

/// Paylaşılan örnek: birleşmiş satırlar dahil her görünür metin.
const AccessibilityGuideline allVisibleTextContrastGuideline =
    AllVisibleTextContrastGuideline();
