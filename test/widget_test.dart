import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nexora_gaming/core/widgets/nexora_logo.dart';
import 'package:nexora_gaming/core/widgets/neon_button.dart';

void main() {
  testWidgets('NexoraLogo paints without throwing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: NexoraLogo(size: 100)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NexoraLogo), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
  });

  testWidgets('NeonButton renders label and handles tap', (tester) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NeonButton(
            label: 'Start',
            icon: Icons.play_arrow,
            onPressed: () => tapped++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('START'), findsOneWidget);
    await tester.tap(find.byType(NeonButton));
    await tester.pump();
    expect(tapped, 1);
  });
}
