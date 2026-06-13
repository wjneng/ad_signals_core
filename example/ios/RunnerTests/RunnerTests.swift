import Flutter
import UIKit
import XCTest

@testable import ad_signals_core

class RunnerTests: XCTestCase {

  func testUnknownMethod() {
    let plugin = AdSignalsCorePlugin()

    let call = FlutterMethodCall(methodName: "unknown", arguments: [])

    let resultExpectation = expectation(description: "result block must be called.")
    plugin.handle(call) { result in
      XCTAssertEqual(String(describing: result), String(describing: FlutterMethodNotImplemented))
      resultExpectation.fulfill()
    }
    waitForExpectations(timeout: 1)
  }

}
