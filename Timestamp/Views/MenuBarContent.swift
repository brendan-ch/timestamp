//
//  MenuBarContent.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.11.30.
//

import SwiftUI

/// The menu shown when the menu bar icon is clicked.
struct MenuBarContent: View {
    @Environment(\.openWindow) private var openWindow

    let timerContext: TimerContext

    private var isRunning: Bool {
        switch timerContext.state {
        case .pending(_):
            return false
        case .running(_):
            return true
        }
    }

    var body: some View {
        Button("Show Timer") {
            TimerWindowController.shared.showTimerWindow()
        }

        if isRunning {
            Button("Stop Timer") {
                try? timerContext.stop()
            }
        }

        Divider()

        Button("Settings…") {
            openWindow(id: "settings")
            NSApp.bringToFront(windowTitle: "Timestamp Settings")
        }

        Divider()

        Button("Quit Timestamp") {
            NSApp.terminate(nil)
        }
    }
}
