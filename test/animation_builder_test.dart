import 'package:badgemagic/models/mode.dart';
import 'package:badgemagic/models/speed.dart';
import 'package:badgemagic/providers/animation_builder_provider.dart';
import 'package:badgemagic/view/animation_builder_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Widget host(AnimationBuilderProvider provider) => ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: AnimationBuilderScreen()),
    );

void main() {
  testWidgets('playback follows each frame duration and loops', (tester) async {
    final provider = AnimationBuilderProvider()
      ..addFrame(text: 'one', durationMs: 1000)
      ..addFrame(text: 'two', durationMs: 2000);
    provider.play();
    expect(provider.currentFrame?.text, 'one');
    await tester.pump(const Duration(milliseconds: 999));
    expect(provider.currentIndex, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(provider.currentIndex, 1);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(provider.currentIndex, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(provider.currentIndex, 0);
    provider.stop();
    await tester.pump(const Duration(seconds: 5));
    expect(provider.currentIndex, 0);
    expect(provider.isPlaying, isFalse);
  });

  test('empty sequence does not play and durations are bounded', () {
    final provider = AnimationBuilderProvider()..play();
    expect(provider.isPlaying, isFalse);
    provider.addFrame(durationMs: 1);
    final frame = provider.frames.single;
    expect(frame.durationMs, AnimationBuilderProvider.minDurationMs);
    provider.updateFrame(frame.id,
        mode: Mode.up, speed: Speed.five, durationMs: 999999);
    expect(provider.frames.single.mode, Mode.up);
    expect(provider.frames.single.speed, Speed.five);
    expect(provider.frames.single.durationMs,
        AnimationBuilderProvider.maxDurationMs);
  });

  testWidgets('removing the playing frame keeps playback valid',
      (tester) async {
    final provider = AnimationBuilderProvider()
      ..addFrame(text: 'one', durationMs: 500)
      ..addFrame(text: 'two', durationMs: 500);
    provider.play();
    await tester.pump(const Duration(milliseconds: 500));
    provider.removeFrame(provider.frames[1].id);
    expect(provider.currentFrame?.text, 'one');
    provider.removeFrame(provider.frames[0].id);
    expect(provider.isPlaying, isFalse);
    expect(provider.currentFrame, isNull);
  });

  testWidgets('screen adds, edits, removes and plays frames', (tester) async {
    final provider = AnimationBuilderProvider();
    await tester.pumpWidget(host(provider));
    await tester.tap(find.byTooltip('Add frame'));
    await tester.tap(find.byTooltip('Add frame'));
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, 'first');
    await tester.enterText(find.byType(TextField).at(1), 'second');
    await tester.tap(find.byTooltip('Remove frame').first);
    await tester.pumpAndSettle();
    expect(provider.frames.single.text, 'second');
    expect(find.widgetWithText(TextField, 'second'), findsOneWidget);
    await tester.tap(find.text('Play'));
    await tester.pump();
    expect(provider.isPlaying, isTrue);
    expect(find.text('Stop'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    expect(provider.isPlaying, isFalse);
  });
}
