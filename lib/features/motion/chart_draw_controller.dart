import 'package:flutter/material.dart';

class ChartDrawController extends ChangeNotifier {
  ChartDrawController({
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOut,
  });

  final Duration duration;
  final Curve curve;

  double progress = 0;
  AnimationController? _controller;
  bool _played = false;

  void attach(TickerProvider vsync, {required bool reduceMotion}) {
    _controller?.dispose();
    if (reduceMotion) {
      progress = 1;
      notifyListeners();
      return;
    }
    _controller = AnimationController(vsync: vsync, duration: duration)
      ..addListener(() {
        progress = _controller!.value;
        notifyListeners();
      });
    if (!_played) {
      _controller!.forward(from: 0);
      _played = true;
    }
  }

  void replay({required bool reduceMotion}) {
    _played = false;
    if (reduceMotion) {
      progress = 1;
      notifyListeners();
      return;
    }
    _controller?.forward(from: 0);
    _played = true;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

class AnimatedLineChart extends StatefulWidget {
  const AnimatedLineChart({
    super.key,
    required this.values,
    required this.color,
    required this.reduceMotion,
    this.height = 60,
  });

  final List<double> values;
  final Color color;
  final bool reduceMotion;
  final double height;

  @override
  State<AnimatedLineChart> createState() => _AnimatedLineChartState();
}

class _AnimatedLineChartState extends State<AnimatedLineChart>
    with SingleTickerProviderStateMixin {
  final ChartDrawController _controller = ChartDrawController();
  String _signature = '';

  @override
  void initState() {
    super.initState();
    _signature = _sig(widget.values);
    _controller.attach(this, reduceMotion: widget.reduceMotion);
  }

  @override
  void didUpdateWidget(covariant AnimatedLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextSig = _sig(widget.values);
    if (nextSig != _signature) {
      _signature = nextSig;
      _controller.replay(reduceMotion: widget.reduceMotion);
    } else if (widget.reduceMotion != oldWidget.reduceMotion) {
      _controller.attach(this, reduceMotion: widget.reduceMotion);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _LinePainter(widget.values, widget.color, _controller.progress),
          size: Size(double.infinity, widget.height),
        );
      },
    );
  }

  String _sig(List<double> values) => values.join(',');
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color, this.progress);

  final List<double> values;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final minVal = values.reduce((a, b) => a < b ? a : b);
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal).abs() < 0.001 ? 1 : (maxVal - minVal);
    final path = Path();
    for (int i = 0; i < values.length; i++) {
      final t = i / (values.length - 1);
      if (t > progress) break;
      final x = t * size.width;
      final normalized = (values[i] - minVal) / range;
      final y = size.height - (normalized * size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.progress != progress;
  }
}
