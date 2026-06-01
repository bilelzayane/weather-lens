import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weather_lens/app.dart';

void main() {
  testWidgets('WeatherLens app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherLensApp());
    expect(find.text('WeatherLens'), findsNothing);
  });
}
