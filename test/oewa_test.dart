import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_oewa/flutter_oewa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFlutterOewaPlatformPositive
    with MockPlatformInterfaceMixin
    implements FlutterOewaPlatform {
  String? lastOfferIdentifier;
  bool? lastDebugMode;

  @override
  Future<String?> initIOLSession(
    String offerIdentifier, [
    bool debugMode = false,
  ]) {
    lastOfferIdentifier = offerIdentifier;
    lastDebugMode = debugMode;
    return Future.value('true');
  }

  @override
  Future<String?> startSession(String? offerIdentifier) {
    lastOfferIdentifier = offerIdentifier;
    return Future.value('true');
  }

  @override
  Future<String?> terminateSession() => Future.value('true');

  @override
  Future<String?> sendLoggedEvents() => Future.value('true');

  @override
  Future<String?> setDebugModeEnabled(bool enable) {
    lastDebugMode = enable;
    return Future.value('true');
  }

  final List<OewaEvent> loggedEvents = [];

  @override
  Future<String?> logEvent(OewaEvent event) {
    loggedEvents.add(event);
    return Future.value('true');
  }

  /// Every call that reached the consent-free SDK, in order.
  final List<String> consentFreeCalls = [];
  Future<String?>? consentFreePageViewResult;

  @override
  Future<String?> initConsentFreeSession(
    String offerIdentifier,
    String baseUrl,
  ) {
    consentFreeCalls.add('init $offerIdentifier $baseUrl');
    return Future.value('true');
  }

  @override
  Future<String?> terminateConsentFreeSession() {
    consentFreeCalls.add('terminate');
    return Future.value('true');
  }

  @override
  Future<String?> logConsentFreePageView(OewaEvent event) {
    consentFreeCalls.add('page view ${event.category}');
    return consentFreePageViewResult ?? Future.value('true');
  }
}

class MockFlutterOewaPlatformNegative
    with MockPlatformInterfaceMixin
    implements FlutterOewaPlatform {
  @override
  Future<String?> initIOLSession(
    String offerIdentifier, [
    bool debugMode = false,
  ]) => Future.value('false');

  @override
  Future<String?> startSession(String? offerIdentifier) =>
      Future.value('false');

  @override
  Future<String?> terminateSession() => Future.value('false');

  @override
  Future<String?> sendLoggedEvents() => Future.value('false');

  @override
  Future<String?> setDebugModeEnabled(bool enable) => Future.value('false');

  @override
  Future<String?> logEvent(OewaEvent event) => Future.value('false');

  @override
  Future<String?> initConsentFreeSession(
    String offerIdentifier,
    String baseUrl,
  ) => Future.value('false');

  @override
  Future<String?> terminateConsentFreeSession() => Future.value('false');

  @override
  Future<String?> logConsentFreePageView(OewaEvent event) =>
      Future.value('false');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final FlutterOewaPlatform initialPlatform = FlutterOewaPlatform.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    FlutterOewaPlatform.instance = initialPlatform;
  });

  group('Positive PlatformChannel results', () {
    test('$MethodChannelFlutterOewa is the default instance', () {
      expect(initialPlatform, isInstanceOf<MethodChannelFlutterOewa>());
    });

    // Test whether SDK method responses are forwarded correctly if positive
    test('initIOLSession returns a positive result', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.initIOLSession('test'), true);
      expect(fakePlatform.lastOfferIdentifier, 'test');
      expect(fakePlatform.lastDebugMode, false);

      expect(await Oewa.initIOLSession('test', debugMode: true), true);
      expect(fakePlatform.lastDebugMode, true);
    });

    test('startSession returns a positive result', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.startSession('test'), true);
    });

    test('terminateSession returns a positive result', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.terminateSession(), true);
    });

    test('sendLoggedEvents returns a positive result', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.sendLoggedEvents(), true);
    });

    test('setDebugModeEnabled returns a positive result', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.setDebugModeEnabled(true), true);
      expect(fakePlatform.lastDebugMode, true);
    });

    test('logEvent returns a positive result', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.logEvent(OewaViewEvent.appeared()), true);
    });
  });

  // Test whether SDK method responses are forwarded correctly if negative
  group('Negative PlatformChannel results', () {
    test('initIOLSession returns a negative result', () async {
      final fakePlatform = MockFlutterOewaPlatformNegative();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.initIOLSession('test'), false);
    });

    test('startSession returns a negative result', () async {
      final fakePlatform = MockFlutterOewaPlatformNegative();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.startSession('test'), false);
    });

    test('terminateSession returns a negative result', () async {
      final fakePlatform = MockFlutterOewaPlatformNegative();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.terminateSession(), false);
    });

    test('sendLoggedEvents returns a negative result', () async {
      final fakePlatform = MockFlutterOewaPlatformNegative();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.sendLoggedEvents(), false);
    });

    test('setDebugModeEnabled returns a negative result', () async {
      final fakePlatform = MockFlutterOewaPlatformNegative();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.setDebugModeEnabled(true), false);
    });

    test('logEvent returns a negative result', () async {
      final fakePlatform = MockFlutterOewaPlatformNegative();
      FlutterOewaPlatform.instance = fakePlatform;

      expect(await Oewa.logEvent(OewaViewEvent.appeared()), false);
    });
  });

  // Test whether behavior is correct when opted in or out
  group('OptOut Methods', () {
    // initIOLSession
    test('session is created if no optOut status defined', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      // session is created successfully
      expect(await Oewa.initIOLSession('test'), true);
    });

    test('session is not created if optOut status is true', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      // opt out
      await Oewa.optOut();

      // session is not created
      expect(await Oewa.initIOLSession('test'), false);
    });

    test(
      'session with default value don\'t track by default is not initialized',
      () async {
        final fakePlatform = MockFlutterOewaPlatformPositive();
        FlutterOewaPlatform.instance = fakePlatform;

        // session is not initialized
        expect(await Oewa.initIOLSession('test', optOutState: true), false);

        // check if opt out status is true
        expect(await Oewa.getOptOutStatus(), true);

        // make sure tracking doesn't track either
        expect(await Oewa.logEvent(OewaViewEvent.appeared()), false);
      },
    );

    // track events
    test('event is tracked if no optOut status defined', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      // event is tracked successfully
      expect(await Oewa.logEvent(OewaViewEvent.appeared()), true);
    });

    test('event is not tracked if optOut status is true', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      // opt out
      await Oewa.optOut();

      // event is not tracked
      expect(await Oewa.logEvent(OewaViewEvent.appeared()), false);
    });

    test(
      'event is tracked again if opted out and then opted in again',
      () async {
        final fakePlatform = MockFlutterOewaPlatformPositive();
        FlutterOewaPlatform.instance = fakePlatform;

        // opt out
        await Oewa.optOut();

        // event is not tracked
        expect(await Oewa.logEvent(OewaViewEvent.appeared()), false);

        // opt in again
        await Oewa.optIn('test');

        // event is tracked successfully
        expect(await Oewa.logEvent(OewaViewEvent.appeared()), true);
      },
    );

    test('getOptOutStatus returns correct status', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;

      // by default the status should be false
      expect(await Oewa.getOptOutStatus(), false);

      // now opt out and it should be opted out now
      await Oewa.optOut();
      expect(await Oewa.getOptOutStatus(), true);

      // now opt in again and check
      await Oewa.optIn('test');
      expect(await Oewa.getOptOutStatus(), false);
    });
  });

  // Test behavior without privacyMode
  group('No privacyMode', () {
    test(
      'Make sure enabled privacy mode works and blocks session start and logging successfully',
      () async {
        final fakePlatform = MockFlutterOewaPlatformPositive();
        FlutterOewaPlatform.instance = fakePlatform;

        // create session with privacy mode enabled and optOutState true
        final sessionStarted = await Oewa.initIOLSession(
          'test',
          privacyMode: true,
          optOutState: true,
        );

        // session should be blocked
        expect(sessionStarted, false);

        // logging an event should also be blocked
        expect(
          await Oewa.logEvent(OewaViewEvent.appeared(), privacyMode: true),
          false,
        );
      },
    );

    test(
      'Trying to opt out of "no privacy" initiated session, works normally and is not blocked',
      () async {
        final fakePlatform = MockFlutterOewaPlatformPositive();
        FlutterOewaPlatform.instance = fakePlatform;

        // create session without privacy mode
        final sessionStarted = await Oewa.initIOLSession(
          'test',
          privacyMode: false,
        );

        // session should have been started successfully
        expect(sessionStarted, true);

        // opt out
        await Oewa.optOut();

        // logging an event should also work
        expect(
          await Oewa.logEvent(OewaViewEvent.appeared(), privacyMode: false),
          true,
        );
      },
    );
  });

  group('Consent-free session', () {
    const baseUrl = 'https://data.example.com';
    late MockFlutterOewaPlatformPositive fakePlatform;

    setUp(() {
      fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;
    });

    // The active session is remembered statically, so reset it between tests.
    tearDown(() async {
      FlutterOewaPlatform.instance = MockFlutterOewaPlatformPositive();
      await Oewa.terminateConsentFreeSession();
    });

    Future<void> startSession() async {
      expect(await Oewa.initConsentFreeSession('test', baseUrl: baseUrl), true);
      expect(fakePlatform.consentFreeCalls, ['init test $baseUrl']);
      fakePlatform.consentFreeCalls.clear();
    }

    test('opted in: a page view reaches both SDKs', () async {
      await startSession();

      expect(
        await Oewa.logEvent(OewaViewEvent.appeared(category: 'article')),
        true,
      );
      expect(fakePlatform.consentFreeCalls, ['page view article']);
      expect(fakePlatform.loggedEvents.single.category, 'article');
    });

    test('opted out: a page view reaches only the consent-free SDK', () async {
      await startSession();
      await Oewa.optOut();

      expect(
        await Oewa.logEvent(OewaViewEvent.appeared(category: 'article')),
        false,
      );
      expect(fakePlatform.consentFreeCalls, ['page view article']);
      expect(fakePlatform.loggedEvents, isEmpty);
    });

    test('other events reach only the consent-based SDK', () async {
      await startSession();

      await Oewa.logEvent(OewaViewEvent.refreshed(category: 'article'));
      await Oewa.logEvent(OewaVideoEvent.play(category: 'article'));

      expect(fakePlatform.consentFreeCalls, isEmpty);
      expect(fakePlatform.loggedEvents, hasLength(2));
    });

    test('nothing extra is sent without a session', () async {
      await Oewa.logEvent(OewaViewEvent.appeared());

      expect(fakePlatform.consentFreeCalls, isEmpty);
      expect(fakePlatform.loggedEvents, hasLength(1));
    });

    test('nothing extra is sent if the session did not start', () async {
      FlutterOewaPlatform.instance = MockFlutterOewaPlatformNegative();
      expect(
        await Oewa.initConsentFreeSession('test', baseUrl: baseUrl),
        false,
      );

      FlutterOewaPlatform.instance = fakePlatform;
      await Oewa.logEvent(OewaViewEvent.appeared());
      expect(fakePlatform.consentFreeCalls, isEmpty);
    });

    test('terminate stops it and leaves the consent-based SDK alone', () async {
      await startSession();

      expect(await Oewa.terminateConsentFreeSession(), true);
      expect(await Oewa.logEvent(OewaViewEvent.appeared()), true);

      expect(fakePlatform.consentFreeCalls, ['terminate']);
      expect(fakePlatform.loggedEvents, hasLength(1));
    });

    test('a failing consent-free SDK does not stop the event', () async {
      await startSession();
      fakePlatform.consentFreePageViewResult = Future.error(
        PlatformException(code: 'error'),
      );

      expect(await Oewa.logEvent(OewaViewEvent.appeared()), true);
      expect(fakePlatform.loggedEvents, hasLength(1));
    });

    test('a slow consent-free SDK does not delay the event', () async {
      await startSession();
      fakePlatform.consentFreePageViewResult = Completer<String?>().future;

      final logged = Oewa.logEvent(OewaViewEvent.appeared());
      expect(await logged.timeout(const Duration(seconds: 1)), true);
      expect(fakePlatform.loggedEvents, hasLength(1));
    });

    test('rejects a base URL that is not an http(s) URL', () async {
      for (final invalid in [
        '',
        'data.example.com',
        'ftp://x.at',
        'https://',
      ]) {
        await expectLater(
          Oewa.initConsentFreeSession('test', baseUrl: invalid),
          throwsArgumentError,
          reason: '"$invalid"',
        );
      }
      expect(fakePlatform.consentFreeCalls, isEmpty);
    });
  });

  group('Debug mode gating', () {
    tearDown(() {
      Oewa.debugModeAllowed = kDebugMode;
    });

    test('debug mode is allowed by default in debug builds', () {
      expect(Oewa.debugModeAllowed, kDebugMode);
    });

    test('initIOLSession never enables debug mode in release builds', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;
      Oewa.debugModeAllowed = false;

      expect(await Oewa.initIOLSession('test', debugMode: true), true);
      expect(fakePlatform.lastDebugMode, false);
    });

    test(
      'setDebugModeEnabled never enables debug mode in release builds',
      () async {
        final fakePlatform = MockFlutterOewaPlatformPositive();
        FlutterOewaPlatform.instance = fakePlatform;
        Oewa.debugModeAllowed = false;

        expect(await Oewa.setDebugModeEnabled(true), true);
        expect(fakePlatform.lastDebugMode, false);
      },
    );

    test('debug mode passes through when allowed', () async {
      final fakePlatform = MockFlutterOewaPlatformPositive();
      FlutterOewaPlatform.instance = fakePlatform;
      Oewa.debugModeAllowed = true;

      await Oewa.initIOLSession('test', debugMode: true);
      expect(fakePlatform.lastDebugMode, true);

      await Oewa.setDebugModeEnabled(false);
      expect(fakePlatform.lastDebugMode, false);
    });
  });
}
