import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/interface/interface.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    ButtonComponentShared button, {
    bool still = false,
  }) => tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!,
      ),
      home: Center(child: button),
    ),
  );

  final button = find.byType(FilledButton);
  double width(WidgetTester tester) => tester.getRect(button).width;

  testWidgets('shrinks when pressed and comes back when released', (
    tester,
  ) async {
    await show(tester, ButtonComponentShared(label: 'Ir', onPressed: () {}));
    final resting = width(tester);

    final finger = await tester.startGesture(tester.getCenter(button));
    await tester.pumpAndSettle();
    expect(width(tester), closeTo(resting * 0.94, 0.01));

    await finger.up();
    await tester.pumpAndSettle();
    expect(width(tester), resting);
  });

  testWidgets('whoever uses it chooses the animation', (tester) async {
    await show(
      tester,
      ButtonComponentShared(
        label: 'Ir',
        onPressed: () {},
        animation: const AnimationButtonShared.sink(depth: 5),
      ),
    );
    final resting = tester.getRect(button);

    final finger = await tester.startGesture(resting.center);
    await tester.pumpAndSettle();
    expect(tester.getRect(button), resting.translate(0, 5));

    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('does not move if the person asks for less motion', (
    tester,
  ) async {
    await show(
      tester,
      ButtonComponentShared(label: 'Ir', onPressed: () {}),
      still: true,
    );
    final resting = width(tester);

    final finger = await tester.startGesture(tester.getCenter(button));
    await tester.pumpAndSettle();
    expect(width(tester), resting);

    await finger.up();
    await tester.pumpAndSettle();
  });

  testWidgets('if it waits, it cannot be pressed again until it finishes', (
    tester,
  ) async {
    final work = Completer<void>();
    var times = 0;
    await show(
      tester,
      ButtonComponentShared(
        label: 'Ir',
        onPressed: () {
          times++;
          return work.future;
        },
        settings: const SettingsButtonShared(waits: true),
      ),
    );

    await tester.tap(button);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();
    expect(times, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    work.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ir'), findsOneWidget);
  });
}
