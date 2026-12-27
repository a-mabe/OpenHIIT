import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openhiit/features/run_timer/widgets/models/timer_list_tile_model.dart';
import 'package:openhiit/features/run_timer/widgets/run_timer_appbar.dart';
import 'package:openhiit/features/run_timer/widgets/timer_card_animated.dart';

/// In landscape the header sits in the left panel, 35/82 of the screen width.
double _headerWidth(Size size) =>
    size.width > size.height ? size.width * 35 / 82 : size.width;

TimerListTileModel _tile({required bool betweenSets}) => TimerListTileModel(
      action: "Break",
      showMinutes: 1,
      interval: 0,
      total: 4,
      seconds: 90,
      set: 3,
      totalSets: 12,
      betweenSets: betweenSets,
    );

void main() {
  for (final size in const [
    Size(360, 640),
    Size(393, 851),
    Size(640, 360),
    Size(851, 393),
  ]) {
    testWidgets(
        'should show set progress and total time without overflowing at '
        '${size.width}x${size.height}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: _headerWidth(size),
              child: Column(children: [
                const SizedBox(
                  height: 80,
                  child: RunTimerAppBar(
                    intervalLabel: "2 of 4",
                    setLabel: "Set 2 of 12 • 10 left",
                    totalLabel: "Total 1:02:05 / 1:20:00",
                  ),
                ),
                for (final betweenSets in const [true, false])
                  TimerCardItemAnimated(
                    animation: const AlwaysStoppedAnimation(1),
                    item: _tile(betweenSets: betweenSets),
                    fontColor: Colors.white,
                    fontWeight: FontWeight.bold,
                    backgroundColor: Colors.transparent,
                    sizeMultiplier: 1.5,
                  ),
              ]),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("Set 2 of 12 • 10 left"), findsOneWidget);
      expect(find.byKey(const Key("run-timer-total-label")), findsOneWidget);
      // Only the rest between sets announces the next set.
      expect(find.text("Next: Set 3 of 12"), findsOneWidget);
    });
  }

  testWidgets('should hide the set label for a single set', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SizedBox(
          height: 80,
          child: RunTimerAppBar(intervalLabel: "1 of 4", setLabel: ""),
        ),
      ),
    ));

    expect(find.text("1 of 4"), findsOneWidget);
    expect(find.textContaining("Set "), findsNothing);
  });
}
