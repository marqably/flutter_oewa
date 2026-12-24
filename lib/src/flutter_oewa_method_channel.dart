import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_oewa_platform_interface.dart';
import 'event_types/oewa_event.dart';

/// An implementation of [FlutterOewaPlatform] that uses method channels.
class MethodChannelFlutterOewa extends FlutterOewaPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_oewa');

  @override
  Future<String?> initIOLSession(
    String offerIdentifier, [
    bool debugMode = false,
  ]) {
    var map = <dynamic, dynamic>{
      'offerIdentifier': offerIdentifier,
      'debugMode': debugMode,
    };

    return methodChannel.invokeMethod<String>('initIOLSession', map);
  }

  @override
  Future<String?> startSession(String? offerIdentifier) {
    var map = <dynamic, dynamic>{'offerIdentifier': offerIdentifier};

    return methodChannel.invokeMethod<String>('startSession', map);
  }

  @override
  Future<String?> terminateSession() {
    return methodChannel.invokeMethod<String>('terminateSession');
  }

  @override
  Future<String?> sendLoggedEvents() {
    return methodChannel.invokeMethod<String>('sendLoggedEvents');
  }

  @override
  Future<String?> setDebugModeEnabled(bool enable) {
    var map = <dynamic, dynamic>{'enable': enable};
    return methodChannel.invokeMethod<String>('setDebugModeEnabled', map);
  }

  @override
  Future<String?> logEvent(OewaEvent event) {
    var map = <dynamic, dynamic>{
      'identifier': event.identifier,
      'state': event.state,
      'category': event.category,
      'comment': event.comment,
      'customParams': event.customParams,
    };

    return methodChannel.invokeMethod<String>('logEvent', map);
  }

  @override
  Future<String?> initConsentFreeSession(
    String offerIdentifier,
    String baseUrl,
  ) {
    var map = <dynamic, dynamic>{
      'offerIdentifier': offerIdentifier,
      'baseUrl': baseUrl,
    };

    return methodChannel.invokeMethod<String>('initConsentFreeSession', map);
  }

  @override
  Future<String?> terminateConsentFreeSession() {
    return methodChannel.invokeMethod<String>('terminateConsentFreeSession');
  }

  @override
  Future<String?> logConsentFreePageView(OewaEvent event) {
    var map = <dynamic, dynamic>{
      'category': event.category,
      'comment': event.comment,
    };

    return methodChannel.invokeMethod<String>('logConsentFreePageView', map);
  }
}
