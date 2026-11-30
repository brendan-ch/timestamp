//
//  DebugHierarchyTests.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.11.30.
//

import XCTest

final class DebugHierarchyTests: TimestampBaseUITests {
    func testDumpHierarchy() throws {
        launchAndShowTimerWindow()
        
        var summary = "windowCount=\(app.windows.count)"
        for (index, window) in app.windows.allElementsBoundByIndex.enumerated() {
            summary += " | [\(index)] id=\(window.identifier) title=\(window.title) frame=\(window.frame)"
        }
        summary += " | timerWindowExists=\(app.windows["Timer"].exists)"
        
        let closeButton = app.buttons["Close window"].firstMatch
        if closeButton.exists {
            summary += " | closeButtonFrame=\(closeButton.frame)"
        } else {
            summary += " | closeButtonMissing"
        }
        
        XCTFail(summary)
    }
}
