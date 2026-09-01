import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('font debug', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  'Roboto Plain',
                  style: TextStyle(fontFamily: 'Roboto', fontSize: 24),
                ),
                Text(
                  'Default Family',
                  style: TextStyle(fontSize: 24),
                ),
                Text(
                  'Sans-Serif',
                  style: TextStyle(fontFamily: 'sans-serif', fontSize: 24),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/font_debug.png'),
    );
  });
}
