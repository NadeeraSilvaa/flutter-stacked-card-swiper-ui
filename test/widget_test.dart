import 'package:flutter_test/flutter_test.dart';
import 'package:night_pulse_mock/main.dart';

void main() {
  testWidgets('App loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const NightPulseMockApp());
    await tester.pump();
    
    expect(find.text('Home'), findsOneWidget);
  });
}
