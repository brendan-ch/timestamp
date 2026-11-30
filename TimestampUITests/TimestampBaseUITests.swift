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
    
    func resetNotificationPermissions() {
        let systempreferencesApp = XCUIApplication(bundleIdentifier: "com.apple.systempreferences")
        func resetNotificationsForListItem(_ item: XCUIElement) {
            item.firstMatch.rightClick()
            systempreferencesApp.menuItems["Reset Notifications…"].firstMatch.click()
            systempreferencesApp.sheets.buttons["Reset Notifications"].firstMatch.click()
        }
        
        launchAndOpenSettings()
        
        app.buttons["Open system notification settings"].firstMatch.click()
        
        // If the app has previously requested to send notifications, their choice will be "remembered"
        // This code resets that state
        systempreferencesApp.activate()
        // Can take a while for the settings to show up on first launch
        let applicationNotificationsHeading = systempreferencesApp.staticTexts["Application Notifications"]
        if !applicationNotificationsHeading.waitForExistence(timeout: 20) {
            app.terminate()
            return
        }
        
        var timestampListItem = systempreferencesApp.buttons["Timestamp, Off"]
        
        if timestampListItem.waitForExistence(timeout: 2) {
            resetNotificationsForListItem(timestampListItem)
        }
        timestampListItem = systempreferencesApp.buttons["Timestamp, Sounds, Desktop"]
        if timestampListItem.waitForExistence(timeout: 2) {
            resetNotificationsForListItem(timestampListItem)
        }
        
        app.terminate()

    }
}
