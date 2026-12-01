//
//  WindowingTests.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.11.30.
//

import XCTest

final class WindowingTests: TimestampBaseUITests {
    func testMenuShowsExpectedItems() throws {
        launchAndShowTimerWindow()
        
        app.statusItems.firstMatch.click()
        
        XCTAssert(app.menuItems["Show Timer"].waitForExistence(timeout: 2))
        XCTAssert(app.menuItems["Settings…"].exists)
        XCTAssert(app.menuItems["Quit Timestamp"].exists)
        // The timer is not running, so there is nothing to stop
        XCTAssert(!app.menuItems["Stop Timer"].exists)
        
        app.typeKey(.escape, modifierFlags: [])
    }
    
    func testStopTimerMenuItemStopsTimer() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()
        
        app.buttons["Start"].firstMatch.click()
        XCTAssert(app.staticTexts["Time remaining: 25:00"].waitForNonExistence(timeout: 5))
        
        app.statusItems.firstMatch.click()
        let stopItem = app.menuItems["Stop Timer"]
        XCTAssert(stopItem.waitForExistence(timeout: 2))
        stopItem.click()
        
        XCTAssert(app.staticTexts["Time remaining: 25:00"].waitForExistence(timeout: 5))
    }
    
    func testCloseWindowWithXButton() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()
        
        let closeButton = app.buttons["Close window"].firstMatch
        XCTAssert(closeButton.waitForExistence(timeout: 5))
        
        closeButton.click()
        
        XCTAssert(app.staticTexts["Time remaining: 25:00"].waitForNonExistence(timeout: 5))
    }
    
    func testShowTimerMenuItemReshowsClosedWindow() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()
        
        app.buttons["Close window"].firstMatch.click()
        XCTAssert(app.staticTexts["Time remaining: 25:00"].waitForNonExistence(timeout: 5))
        
        app.statusItems.firstMatch.click()
        app.menuItems["Show Timer"].firstMatch.click()
        
        XCTAssert(app.staticTexts["Time remaining: 25:00"].waitForExistence(timeout: 5))
    }
    
    func testCloseWindowWithCmdW() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()
        
        XCTAssert(app.buttons["Close window"].waitForExistence(timeout: 5))
        app.typeKey("w", modifierFlags: .command)
        
        XCTAssert(app.staticTexts["Time remaining: 25:00"].waitForNonExistence(timeout: 5))
    }
    
    func testQuitWithCmdQ() throws {
        launchAndShowTimerWindow()
        
        XCTAssert(app.buttons["Close window"].waitForExistence(timeout: 5))
        app.typeKey("q", modifierFlags: .command)
        
        XCTAssertEqual(app.state, XCUIApplication.State.notRunning)
    }
    
    func testCmdWWithSettingsWindowFocusedClosesSettings() throws {
        appendDefaultTimerLaunchArguments()
        launchAndShowTimerWindow()
        
        app.statusItems.firstMatch.click()
        app.menuItems["Settings…"].firstMatch.click()
        
        let focusTextField = app.textFields["Minutes for focus"]
        XCTAssert(focusTextField.waitForExistence(timeout: 5))
        
        app.typeKey("w", modifierFlags: .command)
        
        // ⌘W should close the focused settings window, not the timer panel
        XCTAssert(focusTextField.waitForNonExistence(timeout: 5))
        XCTAssert(app.staticTexts["Time remaining: 25:00"].exists)
    }
}
