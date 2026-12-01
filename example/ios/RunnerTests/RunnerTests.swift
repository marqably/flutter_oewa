import Flutter
import INFOnlineLibrary
import UIKit
import XCTest

@testable import flutter_oewa

class RunnerTests: XCTestCase {

  private func invoke(
    _ plugin: FlutterOewaPlugin,
    method: String,
    arguments: Any? = nil
  ) -> Any? {
    let call = FlutterMethodCall(methodName: method, arguments: arguments)
    let callExpectation = expectation(description: "method \(method) completed")
    var capturedResult: Any?
    plugin.handle(call) { result in
      capturedResult = result
      callExpectation.fulfill()
    }
    wait(for: [callExpectation], timeout: 2)
    return capturedResult
  }

  func testInitIOLSessionDebugModeOffSuppressesLogsAndDebugModeOnEmitsLogs() {
    let plugin = FlutterOewaPlugin()

    // Reset any session started by the host app.
    XCTAssertEqual(invoke(plugin, method: "terminateSession") as? String, "true")

    // 1. Initialize with debugMode: false -> level must be .off and no debug logs recorded.
    let offResult = invoke(
      plugin,
      method: "initIOLSession",
      arguments: ["offerIdentifier": "test_offer", "debugMode": false]
    )
    XCTAssertEqual(offResult as? String, "true")
    XCTAssertEqual(IOLLogging.debugLogLevel(), .off)

    IOLLogging.clearLogs()
    let logOffResult = invoke(
      plugin,
      method: "logEvent",
      arguments: [
        "identifier": "view",
        "state": "appeared",
        "category": "runner_test_debug_off",
      ]
    )
    XCTAssertEqual(logOffResult as? String, "true")

    // Give INFOnlineLibrary's background queue time to process the event before checking logs.
    let quietWait = expectation(description: "wait for async queue while debugMode is off")
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
      quietWait.fulfill()
    }
    wait(for: [quietWait], timeout: 2)
    XCTAssertTrue(IOLLogging.mostRecentLogs(withLimit: 0).isEmpty)

    // 2. Re-initialize with debugMode: true -> level must be .trace and event logs emitted.
    XCTAssertEqual(invoke(plugin, method: "terminateSession") as? String, "true")
    let onResult = invoke(
      plugin,
      method: "initIOLSession",
      arguments: ["offerIdentifier": "test_offer", "debugMode": true]
    )
    XCTAssertEqual(onResult as? String, "true")
    XCTAssertEqual(IOLLogging.debugLogLevel(), .trace)

    IOLLogging.clearLogs()
    let logNotification = expectation(
      forNotification: NSNotification.Name.IOLLogDidUpdate,
      object: nil
    ) { _ in
      IOLLogging.mostRecentLogs(withLimit: 0).contains { $0.contains("runner_test_debug_on") }
    }

    let logOnResult = invoke(
      plugin,
      method: "logEvent",
      arguments: [
        "identifier": "view",
        "state": "appeared",
        "category": "runner_test_debug_on",
      ]
    )
    XCTAssertEqual(logOnResult as? String, "true")
    wait(for: [logNotification], timeout: 3)

    let logs = IOLLogging.mostRecentLogs(withLimit: 0)
    XCTAssertTrue(logs.contains { $0.contains("runner_test_debug_on") })

    // Clean up back to debug off.
    XCTAssertEqual(
      invoke(plugin, method: "setDebugModeEnabled", arguments: ["enable": false]) as? String,
      "true"
    )
    XCTAssertEqual(IOLLogging.debugLogLevel(), .off)
  }

  func testEventHelperMapsPredefinedAndCustomEvents() {
    let viewEvent = EventHelper.getIOLEventFromString(
      eventname: "view.appeared",
      category: "article",
      comment: "hello",
      customParams: ["k": "v"]
    )
    XCTAssertTrue(viewEvent is IOLViewEvent)

    let customEvent = EventHelper.getIOLEventFromString(
      eventname: "custom.action",
      category: "article",
      comment: nil,
      customParams: nil
    )
    XCTAssertTrue(customEvent is IOLCustomEvent)
  }

  func testMissingOfferIdentifierReturnsError() {
    let plugin = FlutterOewaPlugin()
    let error = invoke(plugin, method: "initIOLSession", arguments: [:]) as? FlutterError
    XCTAssertNotNil(error)
    XCTAssertEqual(error?.code, "INVALID_ARGUMENTS")
  }

  func testMissingLogEventArgumentsReturnsError() {
    let plugin = FlutterOewaPlugin()
    let error = invoke(plugin, method: "logEvent", arguments: ["identifier": "view"]) as? FlutterError
    XCTAssertNotNil(error)
    XCTAssertEqual(error?.code, "INVALID_ARGUMENTS")
  }

  func testUnknownMethodReturnsNotImplemented() {
    let plugin = FlutterOewaPlugin()
    let result = invoke(plugin, method: "unknownMethod")
    XCTAssertTrue((result as AnyObject) === FlutterMethodNotImplemented)
  }
}
