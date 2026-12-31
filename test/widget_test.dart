import 'package:flutter_test/flutter_test.dart';
import 'package:week6_clean_app/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('AppTheme builds a light Material3 theme', (tester) async {
    final theme = AppTheme.light();
    expect(theme.useMaterial3, isTrue);
    await tester.pumpWidget(
        MaterialApp(theme: theme, home: const Scaffold(body: Text('ok'))));
    expect(find.text('ok'), findsOneWidget);
  });
}
