import 'package:flutter/material.dart';

/// A global notifier to signal fatal errors to the root widget.
class GlobalErrorNotifier {
  static final ValueNotifier<bool> isFatalError = ValueNotifier<bool>(false);

  static void notifyFatal() {
    isFatalError.value = true;
  }

  static void reset() {
    isFatalError.value = false;
  }
}
