import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horof/about_page.dart';
import 'package:horof/alphabet_data.dart';
import 'package:horof/app_language.dart';
import 'package:horof/app_theme.dart';
import 'package:horof/audio_service.dart';
import 'package:horof/main.dart';
import 'package:horof/privacy_policy_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    SharedPreferences.setMockInitialValues({});
    defaultLanguageBangla.value = true;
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
    expect(find.byKey(const ValueKey('header_brand_title')), findsOneWidget);
    expect(find.text('Horof'), findsOneWidget);
    expect(find.text('আরবি হরফ'), findsOneWidget);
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
    final card0Speaker = find.descendant(
      of: find.byKey(const ValueKey('alphabet_card_0')),
      matching: find.byIcon(Icons.volume_up_rounded),
    );
    expect(card0Speaker, findsOneWidget);

    audio.emitComplete();
    await tester.pump();
    expect(card0Speaker, findsNothing);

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

    expect(find.text('Arabic Alphabet'), findsOneWidget);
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

  testWidgets('Rate App opens Play Store dialog directly without math gate',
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

    expect(find.byKey(const ValueKey('rate_open_store_button')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('rate_open_store_button')));
    await tester.pumpAndSettle();
    expect(storeOpened, isTrue);

    await audio.dispose();
  });

  testWidgets('Spotlight stage explores letters and navigates prev/next',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(MyApp(audioPlayer: audio));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('spotlight_stage')), findsOneWidget);
    expect(find.text('শেখা হয়েছে: 0 / 30'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('spotlight_start_button')));
    await tester.pumpAndSettle();

    expect(audio.playedAssets, ['audio/alif.mp3']);
    expect(find.byKey(const ValueKey('spotlight_glyph_0')), findsOneWidget);
    expect(find.text('শেখা হয়েছে: 1 / 30'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('spotlight_next_button')));
    await tester.pumpAndSettle();

    expect(audio.playedAssets, ['audio/alif.mp3', 'audio/ba.mp3']);
    expect(find.byKey(const ValueKey('spotlight_glyph_1')), findsOneWidget);
    expect(find.text('শেখা হয়েছে: 2 / 30'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('spotlight_prev_button')));
    await tester.pumpAndSettle();

    expect(audio.playedAssets.last, 'audio/alif.mp3');
    expect(find.byKey(const ValueKey('spotlight_glyph_0')), findsOneWidget);

    await audio.dispose();
  });

  testWidgets('Play mode handles wrong and right answers and small screens',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(
      MyApp(
        audioPlayer: audio,
        quizRandom: Random(42),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('mode_quiz_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.byKey(const ValueKey('quiz_mode_view')), findsOneWidget);
    expect(audio.playedAssets.length, 1);

    final targetIndex = arabicAlphabetList.indexWhere(
      (l) => l.audioAsset == audio.playedAssets.last,
    );
    expect(targetIndex, greaterThanOrEqualTo(0));

    final wrongOptionFinder = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('quiz_option_') &&
          widget.key != ValueKey('quiz_option_$targetIndex'),
    );
    await tester.tap(wrongOptionFinder.first);
    await tester.pump();
    expect(find.textContaining('আবার চেষ্টা করো'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey('quiz_option_$targetIndex')));
    await tester.pump();
    expect(find.text('স্কোর: 1'), findsOneWidget);
    expect(find.byKey(const ValueKey('quiz_next_button')), findsOneWidget);

    final cardSize = tester.getSize(find.byKey(ValueKey('quiz_option_$targetIndex')));
    expect(cardSize.width, inInclusiveRange(155, 185));
    expect(cardSize.height, inInclusiveRange(135, 165));
    expect(
      tester.getBottomRight(find.byKey(const ValueKey('quiz_next_button'))).dy,
      lessThanOrEqualTo(870),
    );

    final playedBeforeWait = audio.playedAssets.length;
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const ValueKey('quiz_next_button')), findsOneWidget);
    expect(audio.playedAssets.length, playedBeforeWait);

    await tester.tap(find.byKey(const ValueKey('quiz_next_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('quiz_next_button')), findsNothing);
    expect(audio.playedAssets.length, playedBeforeWait + 1);
    expect(
      find.text('আওয়াজটি শুনে সঠিক হরফটি বাছাই করো!'),
      findsOneWidget,
    );

    for (final size in const [
      Size(320, 640),
      Size(360, 760),
      Size(844, 390),
      Size(1024, 1366),
    ]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'Quiz overflow at $size');
    }

    await audio.dispose();
  });

  testWidgets('Copyright year updates dynamically across drawer and info pages',
      (WidgetTester tester) async {
    final currentYear = DateTime.now().year;
    expect(
      HorofTheme.copyrightNotice(isBangla: true, year: 2028),
      '© 2028 Horof. সর্বস্বত্ব সংরক্ষিত।',
    );
    expect(
      HorofTheme.copyrightNotice(isBangla: false, year: 2028),
      '© 2028 Horof. All Rights Reserved.',
    );
    expect(
      HorofTheme.copyrightNotice(isBangla: false),
      '© $currentYear Horof. All Rights Reserved.',
    );

    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(MyApp(audioPlayer: audio));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    expect(
      find.text('© $currentYear Horof. সর্বস্বত্ব সংরক্ষিত।'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('drawer_about_app')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('about_copyright_text')),
      400,
    );
    expect(
      find.text('© $currentYear Horof. সর্বস্বত্ব সংরক্ষিত।'),
      findsWidgets,
    );

    await tester.tap(find.byKey(const ValueKey('about_back_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer_privacy_policy')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('privacy_copyright_text')),
      400,
    );
    expect(
      find.text('© $currentYear Horof. সর্বস্বত্ব সংরক্ষিত।'),
      findsWidgets,
    );

    await audio.dispose();
  });

  testWidgets('Drawer changes default language and persists across app launch',
      (WidgetTester tester) async {
    final audio = FakeHorofAudioPlayer();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    await tester.pumpWidget(MyApp(audioPlayer: audio));
    await tester.pumpAndSettle();

    expect(find.text('আরবি হরফ'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('drawer_default_language')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('default_lang_english_button')));
    await tester.pumpAndSettle();

    expect(defaultLanguageBangla.value, isFalse);
    expect(find.text('Default Language'), findsOneWidget);

    await tester.tapAt(const Offset(390, 200));
    await tester.pumpAndSettle();
    expect(find.text('Arabic Alphabet'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('language_toggle_button')));
    await tester.pumpAndSettle();
    expect(find.text('আরবি হরফ'), findsOneWidget);
    expect(defaultLanguageBangla.value, isFalse);

    defaultLanguageBangla.value = true;
    appLanguageBangla.value = true;
    await loadDefaultAppLanguage();
    await tester.pumpWidget(MyApp(key: UniqueKey(), audioPlayer: audio));
    await tester.pumpAndSettle();

    expect(defaultLanguageBangla.value, isFalse);
    expect(find.text('Arabic Alphabet'), findsOneWidget);
    expect(find.text('Alif'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('menu_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('default_lang_bangla_button')));
    await tester.pumpAndSettle();
    expect(defaultLanguageBangla.value, isTrue);

    appLanguageBangla.value = false;
    await loadDefaultAppLanguage();
    await tester.pumpWidget(MyApp(key: UniqueKey(), audioPlayer: audio));
    await tester.pumpAndSettle();
    expect(find.text('আরবি হরফ'), findsOneWidget);

    await audio.dispose();
  });
}
