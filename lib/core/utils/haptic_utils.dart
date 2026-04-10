import 'package:flutter/services.dart';

/// Haptic feedback utility functions.

void lightHaptic() => HapticFeedback.lightImpact();

void mediumHaptic() => HapticFeedback.mediumImpact();

void heavyHaptic() => HapticFeedback.heavyImpact();
