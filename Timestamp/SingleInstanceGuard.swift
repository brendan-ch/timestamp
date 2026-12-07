//
//  SingleInstanceGuard.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.12.07.
//

import AppKit

/// Prevents a second copy of the app from running.
///
/// macOS can ask for a second copy through paths the app does not
/// control: Launch Services resolving the bundle identifier to a
/// different registered copy (e.g. a notification click while a build
/// from another location is running), the "Open on login" login item,
/// or session restoration at login. When a duplicate starts, it tells
/// the surviving copy to show the timer window and exits before any UI
/// is built.
@MainActor
enum SingleInstanceGuard {
    /// Pure decision: the PID of the running instance this copy should
    /// yield to, or `nil` if this copy should keep running.
    ///
    /// The tie-break is deterministic: every copy yields to the lowest
    /// other PID. When two copies start near-simultaneously, a naive
    /// "yield if any other copy exists" rule would make both yield and
    /// terminate, leaving no running instance; lowest-PID-wins
    /// guarantees exactly one survivor.
    static func instanceToYieldTo(myPID: pid_t, runningPIDs: [pid_t]) -> pid_t? {
        guard let lowestOtherPID = runningPIDs.filter({ $0 != myPID }).min(),
              lowestOtherPID < myPID else {
            return nil
        }
        return lowestOtherPID
    }

    /// Exits the process when another copy of the app is already
    /// running, after asking that copy to show the timer window.
    ///
    /// The process must exit here rather than terminate through AppKit:
    /// SwiftUI builds the app's scenes even if the surrounding
    /// initializer returns early, and `NSApp.terminate` during
    /// initialization unwinds asynchronously, either of which would
    /// briefly materialize the duplicate menu bar item and timer window.
    static func exitIfDuplicateInstance() {
        guard !isRunningUnderXCTest else {
            return
        }
        guard let bundleIdentifier = Bundle.main.bundleIdentifier else {
            return
        }

        let runningPIDs = NSRunningApplication
            .runningApplications(withBundleIdentifier: bundleIdentifier)
            .map(\.processIdentifier)
        guard instanceToYieldTo(
            myPID: NSRunningApplication.current.processIdentifier,
            runningPIDs: runningPIDs
        ) != nil else {
            return
        }

        DistributedNotificationCenter.default().postNotificationName(
            TimerWindowController.showTimerDistributedNotificationName,
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )
        exit(EXIT_SUCCESS)
    }

    /// UI tests launch a fresh copy of the app for every test; the guard
    /// must not terminate those. App processes launched by the test
    /// runner carry this environment variable.
    private static var isRunningUnderXCTest: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }
}
