import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safetysystem/app.dart';
import 'package:safetysystem/features/home/presentation/home_screen.dart';

void main() {
  testWidgets('OE-1 OE-2 the app starts on the Home screen (SCR-09)', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: PingoApp()));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
