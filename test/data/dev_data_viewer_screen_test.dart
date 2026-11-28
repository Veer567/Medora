import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/core/theme/app_theme.dart';
import 'package:medirem/data/database/app_database.dart';
import 'package:medirem/data/dev/dev_data_viewer_screen.dart';

void main() {
  testWidgets(
    'DevDataViewerScreen mounts and renders header and action buttons',
    (WidgetTester tester) async {
      final testDb = AppDatabase.forTesting(NativeDatabase.memory());

      await tester.pumpWidget(
        ProviderScope(
          overrides: [databaseProvider.overrideWithValue(testDb)],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const DevDataViewerScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Dev Data Viewer'), findsOneWidget);
      expect(find.text('Encrypted Local Database'), findsOneWidget);
      expect(find.text('Seed Demo Data'), findsOneWidget);
      expect(find.text('Export JSON'), findsOneWidget);

      await testDb.close();
    },
  );
}
