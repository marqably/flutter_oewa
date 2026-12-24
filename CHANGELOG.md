# Changelog

## 1.0.0

* Initial version with android and iOS version (SDK version: 2.1.2)

## 1.0.1

* Code optimizations & added github workflow

## 1.0.2

* Improve pub.dev stats for package by providing more infos

## 1.0.3

* Minor Code improvements

## 1.0.4

* Fix bug on android, where events are always logged

## 1.0.5

* Minor bugfix and sdk upgrade

## 1.0.6

* Update native OEWA SDK to v2.6.0

## 1.0.7

* Fix native iOS OEWA SDK integration

## 1.0.8

* Fix native iOS Simulator OEWA SDK integration

## 1.0.9

* Update Android SDK to v2.5.0

## 1.1.0

* Require Flutter 3.44 or newer. Android `minSdk` is now 24 and iOS is 13.0.
* Android: move the plugin build to AGP 9 and the Kotlin DSL. The OEWA `.aar` is bundled inside the plugin, so apps no longer need a `flatDir` repository.
* iOS: add Swift Package Manager support and a privacy manifest. Apple Silicon simulator builds work without excluding `arm64`.
* SDK debug logging is only turned on when you ask for it, and only in debug builds. Android used to enable it in every build.
* Missing method-channel arguments now throw a `PlatformException` instead of crashing on iOS or never returning on Android.

## 1.2.0

* Add OEWA's consent-free measurement (IOMb SDK: iOS 1.2.0, Android 1.1.2). Start it with `Oewa.initConsentFreeSession` and stop it with `Oewa.terminateConsentFreeSession`. While it runs, `Oewa.logEvent` also sends every `OewaViewEvent.appeared` to it, even if the user opted out of the consent-based tracking. Apps that don't start it send no extra data.
* Every app now contains the second SDK, even if it isn't used. If your app already includes IOMb itself, remove your own copy.
* Android: the new SDK adds a small start-up `ContentProvider` and more dependencies, such as RxJava, OkHttp, Retrofit and Moshi. To use it with a `minSdk` below 26, enable core library desugaring in your app.
* iOS: the SDK's privacy manifest declares collected data. Check your App Store privacy details.
