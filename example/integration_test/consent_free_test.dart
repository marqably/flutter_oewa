import 'dart:convert';
import 'dart:io';

import 'package:flutter_oewa/flutter_oewa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Checks what the consent-free SDK really sends, using a local server as its base URL.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  const offerIdentifier = 'test';
  late HttpServer server;
  late List<String> requests;

  Future<bool> startConsentFreeSession() => Oewa.initConsentFreeSession(
    offerIdentifier,
    baseUrl: 'http://127.0.0.1:${server.port}',
  );

  Future<bool> logPageView(String category) =>
      Oewa.logEvent(OewaViewEvent.appeared(category: category));

  /// Waits for the expected page views, then a bit longer to catch extra ones.
  Future<void> expectPageViews(List<String> categories) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (requests.length < categories.length &&
        DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    await Future<void>.delayed(const Duration(seconds: 2));

    expect(
      requests,
      unorderedEquals([
        for (final category in categories)
          'POST /base.io $offerIdentifier view.appeared $category',
      ]),
    );
  }

  setUp(() async {
    requests = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body =
          jsonDecode(await utf8.decodeStream(request)) as Map<String, dynamic>;
      final site = body['si'] as Map<String, dynamic>;
      requests.add(
        '${request.method} ${request.uri.path} '
        '${site['st']} ${site['ev']} ${site['cp']}',
      );
      await request.response.close();
    });
  });

  tearDown(() async {
    await Oewa.terminateConsentFreeSession();
    await Oewa.terminateSession();
    await server.close(force: true);
  });

  testWidgets('accepted: each page view is sent once', (tester) async {
    expect(await startConsentFreeSession(), true);
    await Oewa.initIOLSession(offerIdentifier, optOutState: false);

    expect(await logPageView('accepted_1'), true);
    expect(await logPageView('accepted_2'), true);

    await expectPageViews(['accepted_1', 'accepted_2']);
  });

  testWidgets('declined: page views are still sent', (tester) async {
    expect(await startConsentFreeSession(), true);
    await Oewa.initIOLSession(offerIdentifier, optOutState: true);

    expect(await logPageView('declined_at_start'), false);

    await Oewa.optIn(offerIdentifier);
    await Oewa.optOut();
    expect(await logPageView('declined_later'), false);

    await expectPageViews(['declined_at_start', 'declined_later']);
  });

  testWidgets('only page views are sent', (tester) async {
    expect(await startConsentFreeSession(), true);

    await Oewa.logEvent(OewaViewEvent.refreshed(category: 'refreshed'));
    await Oewa.logEvent(OewaVideoEvent.play(category: 'video'));

    await expectPageViews([]);
  });

  testWidgets('terminated: nothing is sent until the next start', (
    tester,
  ) async {
    await logPageView('before_start');

    expect(await startConsentFreeSession(), true);
    expect(await startConsentFreeSession(), true);
    await logPageView('after_second_start');
    await expectPageViews(['after_second_start']);

    expect(await Oewa.terminateConsentFreeSession(), true);
    expect(await Oewa.terminateConsentFreeSession(), true);
    await logPageView('after_terminate');
    // Skips the check in Dart, so this proves that the native session is gone too.
    await FlutterOewaPlatform.instance.logConsentFreePageView(
      OewaViewEvent.appeared(category: 'after_terminate_native'),
    );
    await expectPageViews(['after_second_start']);

    expect(await startConsentFreeSession(), true);
    await logPageView('after_restart');
    await expectPageViews(['after_second_start', 'after_restart']);
  });
}
