import 'package:agrisense_mobile_707012400128/models/sensor.dart';
import 'package:agrisense_mobile_707012400128/widgets/sensor_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SensorCard menampilkan informasi sensor', (tester) async {
    const sensor = Sensor(
      id: 1,
      namaSensor: 'Sensor Kelembapan',
      jenisSensor: 'kelembapan tanah',
      lokasiLahan: 'Blok A',
      ambangBatas: 40,
    );

    await tester.pumpWidget(const TestApp(sensor: sensor));

    expect(find.text('Sensor Kelembapan'), findsOneWidget);
    expect(find.textContaining('Blok A'), findsOneWidget);
    expect(find.textContaining('40'), findsOneWidget);
  });
}

class TestApp extends StatelessWidget {
  final Sensor sensor;
  const TestApp({super.key, required this.sensor});

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(body: SensorCard(sensor: sensor)),
  );
}
