import 'package:flutter_test/flutter_test.dart';
import 'package:sensor_fusion/main.dart';

void main() {
  testWidgets('App shows sensor fusion page', (WidgetTester tester) async {
    await tester.pumpWidget(const SensorFusionApp());
    expect(find.text('Sensor Fusion'), findsOneWidget);
    expect(find.text('Accelerometer'), findsOneWidget);
  });
}
