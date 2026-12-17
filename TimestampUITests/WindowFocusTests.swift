//
//  WindowFocusTests.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.12.16.
//

import XCTest

/// The timer window must not just appear when shown; the app must become
/// the frontmost app so the panel receives keyboard input.
final class WindowFocusTests: TimestampBaseUITests {
    /// Must be kept in sync with the app target's
    /// `TimerWindowController.showTimerDistributedNotificationName`.
    private static let showTimerDistributedNotificationName = Notification.Name(
        "dev.bchen.Clockwise.showTimer"
    )

    private func waitForAppToFrontmost(timeout: TimeInterval) -> Bool {
        let frontmost = NSPredicate { _, _ in
            NSWorkspace.shared.frontmostApplication?.bundleIdentifier
                == "dev.bchen.Clockwise"
        }
        let result = XCTWaiter.wait(
            for: [expectation(for: frontmost, evaluatedWith: NSObject())],
            timeout: timeout
        )
        return result == .completed
    }

    /// Closes the timer panel and brings TextEdit to the front, so the
    /// timer window is shown while another app owns focus.
    private func closePanelAndActivateTextEdit() {
        app.buttons["Close window"].firstMatch.click()
        XCTAssert(app.buttons["Start"].waitForNonExistence(timeout: 5))

        let textEdit = XCUIApplication(bundleIdentifier: "com.apple.TextEdit")
        textEdit.activate()
    }

    func testShowTimerMenuItemFocusesWindowWhileAnotherAppIsFrontmost() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()

        closePanelAndActivateTextEdit()

        app.statusItems.firstMatch.click()
        let showTimer = app.menuItems["Show Timer"]
        XCTAssert(showTimer.waitForExistence(timeout: 5))
        showTimer.click()

        XCTAssertTrue(
            waitForAppToFrontmost(timeout: 5),
            "Timestamp was not frontmost after Show Timer; frontmost was: "
                + "\(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "nil")"
        )
        XCTAssert(app.buttons["Start"].waitForExistence(timeout: 5))

        // The panel must also be the key window: space starts the timer.
        app.typeKey(.space, modifierFlags: [])
        XCTAssert(app.buttons["Stop"].waitForExistence(timeout: 5))
    }

    /// A duplicate copy which defers to this one asks it to show the
    /// timer window through a distributed notification. That request
    /// arrives with no user gesture, so the app must activate itself.
    func testShowTimerHandoffFromDuplicateFocusesWindow() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()

        closePanelAndActivateTextEdit()

        DistributedNotificationCenter.default().postNotificationName(
            Self.showTimerDistributedNotificationName,
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )

        XCTAssertTrue(
            waitForAppToFrontmost(timeout: 5),
            "Timestamp was not frontmost after the show-timer handoff; frontmost was: "
                + "\(NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? "nil")"
        )
        XCTAssert(app.buttons["Start"].waitForExistence(timeout: 5))

        // The panel must also be the key window: space starts the timer.
        app.typeKey(.space, modifierFlags: [])
        XCTAssert(app.buttons["Stop"].waitForExistence(timeout: 5))
    }
}
