import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:openhiit/features/run_timer/widgets/landscape_control_bar.dart';
import 'package:openhiit/features/run_timer/widgets/models/timer_list_tile_model.dart';
import 'package:openhiit/features/run_timer/widgets/timer_card_animated.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The run timer's landscape layout gives the left panel (timer and control
/// bar) 35 parts and the interval list 47 parts of the screen width.
const _panelFlex = 35;
const _listFlex = 47;

Future<void> _pumpAtSize(WidgetTester tester, Size size, Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(backgroundColor: Colors.black, body: child),
  ));
  await tester.pumpAndSettle();
}

Widget _card(String action, {double sizeMultiplier = 1}) {
  return TimerCardItemAnimated(
    animation: const AlwaysStoppedAnimation(1),
    item: TimerListTileModel(
      action: action,
      showMinutes: 0,
      interval: 3,
      total: 8,
      seconds: 45,
    ),
    fontColor: Colors.white,
    fontWeight: FontWeight.bold,
    backgroundColor: Colors.transparent,
    sizeMultiplier: sizeMultiplier,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('landscape control bar', () {
    // Widths above 600dp get the large icons, but the bar only gets 35/82 of
    // the screen, so phones roughly 600-775dp wide (e.g. 640x360, iPhone SE
    // at 667x375) used to overflow.
    for (final size in const [
      Size(640, 360),
      Size(667, 375),
      Size(740, 360),
      Size(851, 393),
      Size(568, 320),
    ]) {
      testWidgets('should fit its panel at ${size.width}x${size.height}',
          (tester) async {
        await _pumpAtSize(
          tester,
          size,
          Row(children: [
            Expanded(
              flex: _panelFlex,
              child: Column(children: [
                const Spacer(flex: 80),
                Expanded(
                  flex: 20,
                  child: LandscapeControlBar(
                    onRestart: () {},
                    onTogglePlayPause: () {},
                    onAdjustVolume: () {},
                    onSkipNext: () {},
                    onSkipPrevious: () {},
                    paused: false,
                    changeVolume: false,
                    volume: .8,
                    color: Colors.transparent,
                  ),
                ),
              ]),
            ),
            const Spacer(flex: _listFlex),
          ]),
        );

        expect(tester.takeException(), isNull);
        for (final key in const [
          'volume',
          'skip_previous',
          'play_pause',
          'skip_next',
          'restart'
        ]) {
          final rect = tester.getRect(find.byKey(Key(key)));
          expect(rect.right, lessThanOrEqualTo(size.width * _panelFlex / 82),
              reason: '$key should be inside the control bar');
        }
      });
    }
  });

  group('interval card', () {
    // Names that should be shown in full. The test font draws every glyph
    // 1em wide, so it fits far fewer characters than a real font does.
    const fullNames = ['Work', 'Bulgarian split squat'];
    // Names too long for two lines even at the minimum font size: they may be
    // ellipsized, but must stay inside their card.
    const longNames = [
      'Single-arm dumbbell row with rotation',
      'Alternating reverse lunge to knee drive with overhead press',
    ];
    const names = [...fullNames, ...longNames];

    for (final size in const [
      Size(360, 640),
      Size(393, 851),
      Size(640, 360),
      Size(851, 393),
    ]) {
      final landscape = size.width > size.height;
      for (final multiplier in const [1.0, 1.5]) {
        testWidgets(
            'should fit long exercise names at ${size.width}x${size.height} '
            '(size x$multiplier)', (tester) async {
          await _pumpAtSize(
            tester,
            size,
            Row(children: [
              if (landscape) const Spacer(flex: _panelFlex),
              Expanded(
                flex: _listFlex,
                child: SingleChildScrollView(
                  child: Column(children: [
                    for (final name in names)
                      _card(name, sizeMultiplier: multiplier),
                  ]),
                ),
              ),
            ]),
          );

          expect(tester.takeException(), isNull);
          for (final name in names) {
            final card = tester.getRect(find
                .ancestor(
                    of: find.textContaining(name),
                    matching: find.byType(ConstrainedBox))
                .first);
            final paragraph =
                tester.renderObject<RenderParagraph>(find.textContaining(name));
            if (fullNames.contains(name)) {
              expect(paragraph.didExceedMaxLines, isFalse,
                  reason: '"$name" should not be cut off');
            }
            final text = tester.getRect(find.textContaining(name));
            expect(text.bottom, lessThanOrEqualTo(card.bottom),
                reason: '"$name" should not spill out of its card');
            expect(text.right, lessThanOrEqualTo(card.right),
                reason: '"$name" should not spill out of its card');
          }
        });
      }
    }
  });
}
