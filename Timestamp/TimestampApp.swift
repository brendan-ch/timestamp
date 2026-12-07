//
//  TimestampApp.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.01.14.
//

import SwiftUI
import AppKit
import UserNotifications

@main
struct TimestampApp: App {
    @State private var timerContext: TimerContext
    @State private var notificationsContext: NotificationsContext
    @State private var menuBarText: String? = nil

    init() {
        SingleInstanceGuard.exitIfDuplicateInstance()

        let timerContext = TimerContext()
        let notificationsContext = NotificationsContext()

        _timerContext = State(initialValue: timerContext)
        _notificationsContext = State(initialValue: notificationsContext)

        TimerWindowController.shared.configure(
            timerContext: timerContext,
            notificationsContext: notificationsContext
        )
        notificationsContext.defaultActionHandler = {
            TimerWindowController.shared.showTimerWindow()
        }

        // Leave login launches to the "Open on login" login item alone;
        // AppKit's own restore-on-login relaunch would race it and can
        // yield a second copy.
        NSApplication.shared.disableRelaunchOnLogin()

        // Show the timer window on launch
        DispatchQueue.main.async {
            TimerWindowController.shared.showTimerWindow()
        }
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent(timerContext: timerContext)
        } label: {
            HStack {
                Image(systemName: "hourglass")
                if let menuBarText = menuBarText {
                    Text(menuBarText)
                }
            }
        }
        .menuBarExtraStyle(.menu)
        .commands {
            CommandMenu("Timer") {
                Button("Close Timer Window") {
                    TimerWindowController.shared.closeFocusedWindow()
                }
                .keyboardShortcut("w", modifiers: .command)
            }
        }
        .onChange(of: timerContext.state) {
            updateMenuBarText()
        }
        .onChange(of: timerContext.lastTimerStopMetadata) {
            scheduleNotificationIfTimerHasEnded()
        }

        Window("Timestamp Settings", id: "settings") {
            SettingsView()
                .environment(notificationsContext)
        }
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
        .windowResizability(.contentSize)
    }

    private func updateMenuBarText() {
        if case .running(let timeRemaining) = timerContext.state {
            let minutesToDisplay = Int(timeRemaining / 60)
            if minutesToDisplay == 0 {
                menuBarText = "<1m"
            } else {
                menuBarText = "\(minutesToDisplay)m"
            }
        } else {
            menuBarText = nil
        }
    }

    private func scheduleNotificationIfTimerHasEnded() {
        if let lastTimerStopMetadata = timerContext.lastTimerStopMetadata {
            if lastTimerStopMetadata.wasBecauseTimerExpired {
                let request = lastTimerStopMetadata.mode.constructEndingNotification()
                notificationsContext.scheduleIfHasPermission(request)
            }
        }
    }
}
