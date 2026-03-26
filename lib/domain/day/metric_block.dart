class MetricBlock {
  final Map<String, dynamic> auto;
  final Map<String, dynamic> manual;
  final Map<String, dynamic> effective;

  const MetricBlock({
    required this.auto,
    required this.manual,
    required this.effective,
  });

  factory MetricBlock.empty() {
    return const MetricBlock(
      auto: {},
      manual: {},
      effective: {},
    );
  }
}
