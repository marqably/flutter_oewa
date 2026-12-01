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
