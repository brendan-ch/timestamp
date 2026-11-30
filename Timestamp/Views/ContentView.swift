//
//  ContentView.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.01.14.
//

import SwiftUI
import UserNotifications

struct ContentView: View {
    @Environment(TimerContext.self) private var timerContext
    
    @Environment(\.openWindow) private var openWindow
    
    /// The timer mode selection to show in the UI.
    /// Must be kept in sync manually with the timer context.
    @State private var timerModeSelection: TimerMode = .focusMode
    
    @State private var hideGrantNotificationPermissionCallout = false {
        didSet {
            UserDefaults.standard.set(hideGrantNotificationPermissionCallout, forKey: UserDefaults.hideGrantNotificationPermissionCallout)
        }
    }
    
    private var isRunning: Bool {
        switch timerContext.state {
        case .pending(_):
            return false
        case .running(_):
            return true
        }

    }
    private var buttonText: String {
        isRunning ? "Stop" : "Start"
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                if !isRunning {
                    Picker("Timer mode", selection: $timerModeSelection) {
                        Text("Focus").tag(TimerMode.focusMode)
                        Text("Break").tag(TimerMode.breakMode)
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    
                    Button {
                        timerModeSelection = timerModeSelection.next()
                    } label: {
                        EmptyView()
                    }
                    .hidden()
                    .keyboardShortcut("`", modifiers: [])
                }
                Spacer()
                
                Button {
                    openSettingsWindow()
                } label: {
                    EmptyView()
                }
                .hidden()
                .keyboardShortcut(",", modifiers: .command)
            }
            .frame(minHeight: 32)
            
            if !hideGrantNotificationPermissionCallout {
                NotificationPermissionCalloutView() {
                    hideGrantNotificationPermissionCallout = true
                }
            }
            
            ClockView()
                .environment(timerContext)
            
            HStack {
                Button {
                    if isRunning {
                        try? timerContext.stop()
                    } else {
                        try? timerContext.start()
                    }
                } label: {
                    HStack {
                        Text(buttonText)
                    }
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .keyboardShortcut(.space, modifiers: [])
            }
        }
        .onChange(of: timerModeSelection) {
            try? timerContext.updatePendingTimerFromProvidedMode(timerModeSelection)
        }
        .onChange(of: timerContext.state) {
            if case .pending(let mode) = timerContext.state {
                timerModeSelection = mode
            }
        }
        .padding()
        .frame(width: 320)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay(alignment: .topLeading) {
            Button {
                TimerWindowController.shared.closeTimerWindow()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close window")
            .padding(8)
        }
    }

    private func openSettingsWindow() {
        openWindow(id: "settings")
        NSApp.bringToFront(windowTitle: "Timestamp Settings")
    }
}

#Preview {
    ContentView()
        .environment(TimerContext())
        .environment(NotificationsContext())
}
