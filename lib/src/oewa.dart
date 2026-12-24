import 'dart:async';

import 'event_types/oewa_event.dart';
import 'flutter_oewa_platform_interface.dart';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String optOutSharedPrefKey = 'oewa_opted_out_status';
const String sessionDetailsSharedPrefKey = 'oewa_session_details';

class Oewa {
  /// Whether the native SDK debug mode may be enabled.
  ///
  /// Defaults to [kDebugMode], so profile and release builds never enable
  /// SDK debug logging, even if `debugMode: true` is passed.
  @visibleForTesting
  static bool debugModeAllowed = kDebugMode;

  static bool _consentFreeSessionActive = false;

  /// Opens a new session, that can be used to track events using [logEvent] later on.
  ///
  /// If you are developing [debugMode] will help you by providing logs about the events that are being sent.
  ///
  /// If [privacyMode] is set to `true` (default) we are going to check the opt out status automatically. (set this to `false` if you don't need opt outs or you implement it yourself)
  /// To set the default optOutStatus you want to start with, you can provide [optOutStatus] with a value, where `true` means, that no requests will be made until the user manually opts in using [optIn], because the user is opted out.
  static Future<bool> initIOLSession(
    String offerIdentifier, {
    bool debugMode = false,
    bool? privacyMode = true,
    bool? optOutState,
  }) async {
    // if we pass a default opt out status -> set it before we continue
    if (optOutState != null && await getOptOutStatus() != optOutState) {
      if (optOutState == true) {
        await optOut();
      } else {
        await optIn(offerIdentifier);
      }
    }

    // if we want to check the opt in status, we check shared preferences for the opt in status
    if (privacyMode == true) {
      // if get opt out status is true -> don't do anything else
      if (await getOptOutStatus()) {
        return false;
      }
    }

    final res = await FlutterOewaPlatform.instance.initIOLSession(
      offerIdentifier,
      debugMode && debugModeAllowed,
    );
    return res == 'true';
  }

  /// Starts a session to track and send events to the OEWA server.
  static Future<bool> startSession(String offerIdentifier) async {
    if (await getOptOutStatus()) {
      return false;
    }

    final res = await FlutterOewaPlatform.instance.startSession(
      offerIdentifier,
    );

    return res == 'true';
  }

  /// Starts the session of OEWA's consent-free SDK, which runs next to the consent-based one.
  ///
  /// From then on [logEvent] also sends every [OewaViewEvent.appeared] to the consent-free SDK, even if the user opted out using [optOut].
  /// Call this once at every app start, before the first page view. OEWA gives you the [offerIdentifier] and the [baseUrl].
  /// To change them while a session is running, call [terminateConsentFreeSession] first. iOS ignores the new values otherwise.
  ///
  /// OEWA requires an opt-out for this measurement too: call [terminateConsentFreeSession] and don't start the session again until the user allows it. The plugin does not remember that choice.
  static Future<bool> initConsentFreeSession(
    String offerIdentifier, {
    required String baseUrl,
  }) async {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        !(uri.isScheme('https') || uri.isScheme('http')) ||
        uri.host.isEmpty) {
      throw ArgumentError.value(baseUrl, 'baseUrl', 'must be an http(s) URL');
    }

    final res = await FlutterOewaPlatform.instance.initConsentFreeSession(
      offerIdentifier,
      baseUrl,
    );
    return _consentFreeSessionActive = res == 'true';
  }

  /// Terminates the consent-free session. The consent-based session is not affected.
  static Future<bool> terminateConsentFreeSession() async {
    _consentFreeSessionActive = false;

    final res = await FlutterOewaPlatform.instance
        .terminateConsentFreeSession();
    return res == 'true';
  }

  /// Terminates a session and stops tracking and sending events to the OEWA server.
  static Future<bool> terminateSession() async {
    final res = await FlutterOewaPlatform.instance.terminateSession();
    return res == 'true';
  }

  /// The IOLib controls sending of the measurement data independently and entirely transparently. sendLoggedEvents may be accessed to force sending of the data. The IOLib then attempts to send the measured data immediately or to resend it, as soon as a data connection has been established.
  static Future<bool> sendLoggedEvents() async {
    final res = await FlutterOewaPlatform.instance.sendLoggedEvents();
    return res == 'true';
  }

  /// The measurement library can be put into debug mode. Various outputs in the log flow are generated here (errors, warnings, information, events and requests).
  ///
  /// Debug mode is only enabled in debug builds; in profile and release builds `enable` is ignored and debug mode is turned off.
  static Future<bool> setDebugModeEnabled(bool enable) async {
    final res = await FlutterOewaPlatform.instance.setDebugModeEnabled(
      enable && debugModeAllowed,
    );
    return res == 'true';
  }

  /// Logs/Tracks a user event
  /// This is the most important method in this package, because this allows us to set up the tracking and analyse user actions.
  ///
  /// You can pass any [event] that extends [OewaEvent] to this method. You can find all available predefined events in [./lib/src/event_types/]. You can also create your own events by extending [OewaEvent].
  /// If [privacyMode] is set to `true` (default) we are going to check the opt out status automatically. (set this to `false` if you don't need opt outs or you implement it yourself)
  ///
  /// If a consent-free session is running (see [initConsentFreeSession]), it gets every [OewaViewEvent.appeared] too, whatever the opt out status is. The returned value only describes the consent-based SDK.
  static Future<bool> logEvent(
    OewaEvent event, {
    bool? privacyMode = true,
  }) async {
    if (_consentFreeSessionActive &&
        event.identifier == 'view' &&
        event.state == 'appeared') {
      // Not awaited: a slow or failing consent-free SDK must not hold up the consent-based event.
      unawaited(
        FlutterOewaPlatform.instance
            .logConsentFreePageView(event)
            .then<void>(
              (_) {},
              onError: (Object e) =>
                  debugPrint('Consent-free page view was not logged: $e'),
            ),
      );
    }

    // if we want to check the opt in status, we check shared preferences for the opt in status
    if (privacyMode == true) {
      if (await getOptOutStatus()) {
        return false;
      }
    }

    // if not, we don't track the event
    final res = await FlutterOewaPlatform.instance.logEvent(event);

    return res == 'true';
  }

  /// Opts the user out of tracking by terminating the current session and making sure no further events are sent
  /// The opt in state is saved in shared preferences
  static Future<bool> optOut() async {
    // terminate current session
    await terminateSession();

    // now save the opt in status in shared preferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return await prefs.setBool(optOutSharedPrefKey, true);
  }

  /// Opts the user in again of tracking by resetting the opt out status in shared preferences and starting a new session
  static Future<bool> optIn(String offerIdentifier) async {
    // now save the opt in status in shared preferences
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // remove the opt out state "cookkie"
    await prefs.remove(optOutSharedPrefKey);

    // start a new session
    return await startSession(offerIdentifier);
  }

  /// Returns the current opt out status
  static Future<bool> getOptOutStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final optedOut = prefs.getBool(optOutSharedPrefKey) ?? false;

    return optedOut;
  }
}
