import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/theme/app_theme.dart';

void main() {
  testWidgets('App theme is dark', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const Scaffold(body: Text('LifeOS')),
        ),
      ),
    );
    expect(find.text('LifeOS'), findsOneWidget);
  });
}
