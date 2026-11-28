import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medirem/app.dart';

void main() {
  testWidgets('MediRemApp mounts and renders initial screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MediRemApp()));
    await tester.pumpAndSettle();

    expect(find.text('Today Tray (Phase 0 Skeleton)'), findsOneWidget);
  });
}
