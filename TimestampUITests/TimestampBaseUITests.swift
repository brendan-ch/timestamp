//
//  TimestampUITests.swift
//  TimestampUITests
//
//  Created by Brendan Chen on 2026.01.14.
//

import XCTest

@MainActor
class TimestampBaseUITests: XCTestCase {
    var app: XCUIApplication = XCUIApplication()
    
    // MARK: setup
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        app = XCUIApplication()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    // MARK: Launch helpers
    
    /// For tests which depend on the default focus/break times of 25/5,
    /// use this method to initialize the UserDefaults container.
    func appendDefaultTimerLaunchArguments() {
        app.launchArguments += ["-focusIntervalSeconds", "1500", "-breakIntervalSeconds", "300"]
    }
    
    func launchAndShowTimerWindow() {
        app.launch()
        
        if !app.buttons["Start"].firstMatch.waitForExistence(timeout: 5) {
            // The timer window is not open yet; open it via the menu bar menu
            app.statusItems.firstMatch.click()
            app.menuItems["Show Timer"].firstMatch.click()
        }
    }
    
    func launchAndOpenSettings() {
        app.launch()
        app.statusItems.firstMatch.click()
        app.menuItems["Settings…"].firstMatch.click()
    }
    
    // MARK: Reusable flows
    
}
