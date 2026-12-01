import 'package:flutter_oewa/flutter_oewa.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Logs events with debugMode false and true', (
    WidgetTester tester,
  ) async {
    // Initialize session with debugMode disabled
    final bool initOffSuccessful = await Oewa.initIOLSession(
      'test',
      debugMode: false,
      optOutState: false,
    );
    expect(initOffSuccessful, true);

    final bool logOffSuccessful = await Oewa.logEvent(
      OewaViewEvent.appeared(category: 'integration_debug_off'),
    );
    expect(logOffSuccessful, true);

    // Re-initialize session with debugMode enabled
    final bool initOnSuccessful = await Oewa.initIOLSession(
      'test',
      debugMode: true,
      optOutState: false,
    );
    expect(initOnSuccessful, true);

    final bool logOnSuccessful = await Oewa.logEvent(
      OewaViewEvent.appeared(category: 'integration_debug_on'),
    );
    expect(logOnSuccessful, true);

    final bool sendLoggedEventsSuccessful = await Oewa.sendLoggedEvents();
    expect(sendLoggedEventsSuccessful, true);

    final bool disableDebugSuccessful = await Oewa.setDebugModeEnabled(false);
    expect(disableDebugSuccessful, true);

    final bool enableDebugSuccessful = await Oewa.setDebugModeEnabled(true);
    expect(enableDebugSuccessful, true);

    final bool terminateSuccessful = await Oewa.terminateSession();
    expect(terminateSuccessful, true);

    final bool startSuccessful = await Oewa.startSession('test');
    expect(startSuccessful, true);
  });

  testWidgets('Test opt out and in', (WidgetTester tester) async {
    final bool initSuccessful = await Oewa.initIOLSession(
      'test',
      optOutState: false,
    );
    expect(initSuccessful, true);

    await Oewa.optOut();

    final bool logWhileOptedOut = await Oewa.logEvent(OewaViewEvent.appeared());
    expect(logWhileOptedOut, false);

    await Oewa.optIn('test');

    final bool logAfterOptIn = await Oewa.logEvent(OewaViewEvent.appeared());
    expect(logAfterOptIn, true);
  });

  testWidgets('Test opt out by default', (WidgetTester tester) async {
    final bool initSuccessful = await Oewa.initIOLSession(
      'test',
      optOutState: true,
    );
    expect(initSuccessful, false);

    final bool logWhileOptedOut = await Oewa.logEvent(OewaViewEvent.appeared());
    expect(logWhileOptedOut, false);

    await Oewa.optIn('test');

    final bool logAfterOptIn = await Oewa.logEvent(OewaViewEvent.appeared());
    expect(logAfterOptIn, true);
  });
}
