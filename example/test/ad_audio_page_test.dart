/*
 * This file is a part of the Yandex Advertising Network
 *
 * Version for Flutter (C) 2026 YANDEX
 *
 * You may not use this file except in compliance with the License.
 * You may obtain a copy of the License at https://legal.yandex.com/partner_ch/
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yandex_mobileads_sample/pages/ad_audio_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('yandex_mobileads.mobileAds');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  testWidgets('opening settings reads SDK values; buttons apply changes',
      (tester) async {
    final calls = <MethodCall>[];
    var muted = true;
    var volume = 0.75;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'getAdMuted':
          return muted;
        case 'getAdVolume':
          return volume;
        case 'setAdMuted':
          muted = call.arguments as bool;
          return null;
        case 'setAdVolume':
          volume = call.arguments as double;
          return null;
        default:
          fail('Unexpected method: ${call.method}');
      }
    });

    await tester.pumpWidget(const MaterialApp(home: AdAudioPage()));
    await tester.pumpAndSettle();
    expect(calls.map((call) => call.method), ['getAdMuted', 'getAdVolume']);
    expect(find.text('Muted'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 0.75);

    await tester.tap(find.text('Unmute ads'));
    await tester.pumpAndSettle();
    expect(find.text('Unmuted'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 0.75);

    tester.widget<Slider>(find.byType(Slider)).onChanged!(0.375);
    await tester.pump();
    await tester.tap(find.text('Mute ads'));
    await tester.pumpAndSettle();
    expect(find.text('Muted'), findsOneWidget);
    expect(volume, 0.75);
    expect(tester.widget<Slider>(find.byType(Slider)).value, 0.375);

    await tester.tap(find.text('Apply volume'));
    await tester.pumpAndSettle();
    expect(find.text('Muted'), findsOneWidget);
    expect(volume, 0.375);

    final setters = calls.where((call) => call.method.startsWith('set'));
    expect(setters.map((call) => call.method),
        ['setAdMuted', 'setAdMuted', 'setAdVolume']);
    expect(setters.map((call) => call.arguments), [false, true, 0.375]);
  });
}
