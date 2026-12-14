import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horof/about_page.dart';
import 'package:horof/alphabet_data.dart';
import 'package:horof/app_language.dart';
import 'package:horof/audio_service.dart';
import 'package:horof/main.dart';
import 'package:horof/parental_gate.dart';
import 'package:horof/privacy_policy_page.dart';

class FakeHorofAudioPlayer implements HorofAudioPlayer {
  final List<String> playedAssets = [];
  final StreamController<void> _completeController =
      StreamController<void>.broadcast();
  bool disposed = false;

  @override
  Stream<void> get onComplete => _completeController.stream;

  @override
  Future<void> playAsset(String assetPath) async {
    playedAssets.add(assetPath);
  }

  void emitComplete() {
    _completeController.add(null);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {
    disposed = true;
    await _completeController.close();
  }
}

void main() {
  setUp(() {
    appLanguageBangla.value = true;
  });

  test('All 30 Arabic alphabet entries map to valid local MP3 assets', () {
    expect(arabicAlphabetList.length, 30);
    for (final letter in arabicAlphabetList) {
      final file = File('assets/${letter.audioAsset}');
      expect(
        file.existsSync(),
        isTrue,
        reason: 'Missing audio asset: assets/${letter.audioAsset}',
      );
      expect(file.lengthSync(), greaterThan(1000));
    }
  });

  testWidgets('Handles zero-size initial frame without layout assertion errors',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(Size.zero);
    await tester.pumpWidget(MyApp(audioPlayer: audio));
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Horof - আরবি হরফ'), findsOneWidget);
    await audio.dispose();
  });

  testWidgets('Renders all 30 letters, toggles language, and plays audio on tap',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(MyApp(audioPlayer: audio));
    await tester.pumpAndSettle();

    expect(find.text('আলিফ'), findsOneWidget);
    expect(find.text('A Product of Bangladesh 🇧🇩'), findsOneWidget);

    final alifCenter = tester.getCenter(find.byKey(const ValueKey('alphabet_card_0')));
    final taCenter = tester.getCenter(find.byKey(const ValueKey('alphabet_card_2')));
    expect(alifCenter.dx, greaterThan(taCenter.dx));

    await tester.tap(find.byKey(const ValueKey('alphabet_card_0')));
    await tester.pump();
    expect(audio.playedAssets, ['audio/alif.mp3']);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);

    audio.emitComplete();
    await tester.pump();
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('alphabet_card_29')),
      250,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('alphabet_card_29')));
    await tester.pump();
    expect(audio.playedAssets, ['audio/alif.mp3', 'audio/ya.mp3']);

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('language_toggle_button')),
      -250,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language_toggle_button')));
    await tester.pumpAndSettle();

    expect(find.text('Horof - Arabic'), findsOneWidget);
    expect(find.text('Alif'), findsOneWidget);
    await audio.dispose();
  });

  testWidgets('Layouts cleanly on small phone, tablet, and high text scale',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    for (final size in const [
      Size(320, 640),
      Size(844, 390),
      Size(1024, 1366),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: MyApp(audioPlayer: audio),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Failed at size $size');
    }
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await audio.dispose();
  });

  testWidgets('Drawer opens AboutPage and PrivacyPolicyPage with contact email',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(MyApp(audioPlayer: audio));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer_about_app')));
    await tester.pumpAndSettle();

    expect(find.byType(AboutPage), findsOneWidget);
    expect(find.textContaining('tauhidulislam252@gmail.com'), findsOneWidget);
    expect(find.textContaining('Android 7.0'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('about_back_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer_privacy_policy')));
    await tester.pumpAndSettle();

    expect(find.byType(PrivacyPolicyPage), findsOneWidget);
    expect(find.textContaining('tauhidulislam252@gmail.com'), findsOneWidget);

    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('privacy_copy_email_button')),
      300,
    );
    await tester.tap(find.byKey(const ValueKey('privacy_copy_email_button')));
    await tester.pumpAndSettle();
    expect(copiedText, 'tauhidulislam252@gmail.com');

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
    await audio.dispose();
  });

  testWidgets('Parental Gate blocks wrong answers and permits valid math solve',
      (WidgetTester tester) async {
    bool? gateResult;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              gateResult = await showParentalGate(
                context,
                isBangla: false,
                challengeOverride: const ParentalChallenge(
                  left: 6,
                  right: 7,
                  addend: 5,
                ),
              );
            },
            child: const Text('Launch Gate'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Launch Gate'));
    await tester.pumpAndSettle();
    expect(find.text('(6 × 7) + 5 = ?'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('parental_gate_input')),
      '10',
    );
    await tester.tap(find.byKey(const ValueKey('parental_gate_submit')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect answer. Please try again.'), findsOneWidget);
    expect(gateResult, isNull);

    final promptText = tester
        .widget<Text>(find.byKey(const ValueKey('parental_gate_prompt')))
        .data!;
    final match = RegExp(r'\((\d+) × (\d+)\) \+ (\d+)').firstMatch(promptText)!;
    final answer = (int.parse(match.group(1)!) * int.parse(match.group(2)!)) +
        int.parse(match.group(3)!);

    await tester.enterText(
      find.byKey(const ValueKey('parental_gate_input')),
      answer.toString(),
    );
    await tester.tap(find.byKey(const ValueKey('parental_gate_submit')));
    await tester.pumpAndSettle();
    expect(gateResult, isTrue);
  });

  testWidgets('Rate App requires passing Parental Gate before Play Store action',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    var storeOpened = false;
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(
      MyApp(
        audioPlayer: audio,
        onOpenStoreListing: () async {
          storeOpened = true;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer_rate_app')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('parental_gate_prompt')), findsOneWidget);
    expect(find.byKey(const ValueKey('rate_open_store_button')), findsNothing);

    final promptText = tester
        .widget<Text>(find.byKey(const ValueKey('parental_gate_prompt')))
        .data!;
    final match = RegExp(r'\((\d+) × (\d+)\) \+ (\d+)').firstMatch(promptText)!;
    final answer = (int.parse(match.group(1)!) * int.parse(match.group(2)!)) +
        int.parse(match.group(3)!);

    await tester.enterText(
      find.byKey(const ValueKey('parental_gate_input')),
      answer.toString(),
    );
    await tester.tap(find.byKey(const ValueKey('parental_gate_submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('rate_open_store_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rate_open_store_button')));
    await tester.pumpAndSettle();
    expect(storeOpened, isTrue);

    await audio.dispose();
  });
}
