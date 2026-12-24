import 'package:flutter/services.dart';
import 'package:flutter_oewa/flutter_oewa.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final MethodChannelFlutterOewa platform = MethodChannelFlutterOewa();
  const MethodChannel channel = MethodChannel('flutter_oewa');
  final List<MethodCall> log = <MethodCall>[];

  setUp(() {
    log.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          log.add(methodCall);
          return 'true';
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('initIOLSession defaults debugMode to false', () async {
    expect(await platform.initIOLSession('test'), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'initIOLSession',
        arguments: <String, Object?>{
          'offerIdentifier': 'test',
          'debugMode': false,
        },
      ),
    ]);
  });

  test('initIOLSession with debugMode false', () async {
    expect(await platform.initIOLSession('test', false), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'initIOLSession',
        arguments: <String, Object?>{
          'offerIdentifier': 'test',
          'debugMode': false,
        },
      ),
    ]);
  });

  test('initIOLSession with debugMode true', () async {
    expect(await platform.initIOLSession('test', true), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'initIOLSession',
        arguments: <String, Object?>{
          'offerIdentifier': 'test',
          'debugMode': true,
        },
      ),
    ]);
  });

  test('startSession', () async {
    expect(await platform.startSession('test'), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'startSession',
        arguments: <String, Object?>{'offerIdentifier': 'test'},
      ),
    ]);
  });

  test('terminateSession', () async {
    expect(await platform.terminateSession(), 'true');
    expect(log, <Matcher>[isMethodCall('terminateSession', arguments: null)]);
  });

  test('sendLoggedEvents', () async {
    expect(await platform.sendLoggedEvents(), 'true');
    expect(log, <Matcher>[isMethodCall('sendLoggedEvents', arguments: null)]);
  });

  test('setDebugModeEnabled', () async {
    expect(await platform.setDebugModeEnabled(true), 'true');
    expect(await platform.setDebugModeEnabled(false), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'setDebugModeEnabled',
        arguments: <String, Object?>{'enable': true},
      ),
      isMethodCall(
        'setDebugModeEnabled',
        arguments: <String, Object?>{'enable': false},
      ),
    ]);
  });

  test('logEvent sends minimal payload', () async {
    expect(await platform.logEvent(OewaViewEvent.appeared()), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'logEvent',
        arguments: <String, Object?>{
          'identifier': 'view',
          'state': 'appeared',
          'category': null,
          'comment': null,
          'customParams': null,
        },
      ),
    ]);
  });

  test('logEvent sends full payload', () async {
    final event = OewaViewEvent.appeared(
      category: 'article',
      comment: 'home_screen',
      customParams: <String, String>{'articleId': '42', 'section': 'news'},
    );

    expect(await platform.logEvent(event), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'logEvent',
        arguments: <String, Object?>{
          'identifier': 'view',
          'state': 'appeared',
          'category': 'article',
          'comment': 'home_screen',
          'customParams': <String, String>{
            'articleId': '42',
            'section': 'news',
          },
        },
      ),
    ]);
  });

  test('consent-free methods', () async {
    final event = OewaViewEvent.appeared(
      category: 'article',
      comment: 'home_screen',
      customParams: <String, String>{'articleId': '42'},
    );

    expect(
      await platform.initConsentFreeSession('test', 'https://data.example.com'),
      'true',
    );
    expect(await platform.logConsentFreePageView(event), 'true');
    expect(await platform.terminateConsentFreeSession(), 'true');
    expect(log, <Matcher>[
      isMethodCall(
        'initConsentFreeSession',
        arguments: <String, Object?>{
          'offerIdentifier': 'test',
          'baseUrl': 'https://data.example.com',
        },
      ),
      isMethodCall(
        'logConsentFreePageView',
        arguments: <String, Object?>{
          'category': 'article',
          'comment': 'home_screen',
        },
      ),
      isMethodCall('terminateConsentFreeSession', arguments: null),
    ]);
  });
}
