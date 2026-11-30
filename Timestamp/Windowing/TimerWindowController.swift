//
//  TimerWindowController.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.11.30.
//

import AppKit
import SwiftUI

/// The timer window is a borderless panel, similar to the Spotlight search
/// window. Borderless windows cannot become key unless `canBecomeKey` is
/// overridden.
final class TimerPanel: NSPanel {
    override var canBecomeKey: Bool {
        true
    }
}

/// Owns the floating, always-on-top window which displays the timer.
///
/// The window is an `NSPanel` configured to stay visible above other apps'
/// windows (even fullscreen ones), without the standard macOS traffic light
/// buttons. It hosts the SwiftUI `ContentView`.
@MainActor
final class TimerWindowController: NSObject, NSWindowDelegate {
    static let shared = TimerWindowController()

    /// Defaults key storing the window frame from the last time the window
    /// was moved. The window is only positioned by us if this key is absent.
    private static let userFrameDefaultsKey = "TimerWindowUserFrame"

    private var timerContext: TimerContext?
    private var notificationsContext: NotificationsContext?
    private var panel: NSPanel?

    /// Provides the contexts which the timer window's content observes.
    /// Must be called before the first call to `showTimerWindow()`.
    func configure(timerContext: TimerContext, notificationsContext: NotificationsContext) {
        self.timerContext = timerContext
        self.notificationsContext = notificationsContext
    }

    /// Brings the timer window to the front, creating it if necessary.
    func showTimerWindow() {
        let panel = getOrCreatePanel()

        panel.makeKeyAndOrderFront(nil)
        panel.orderFrontRegardless()
        NSApp.activate()
    }

    /// Closes the timer window. The window is kept around for the next
    /// call to `showTimerWindow()`.
    ///
    /// `performClose(_:)` cannot be used here: it is a no-op for windows
    /// without a close button (this panel is borderless), so the window is
    /// removed from the screen directly instead.
    func closeTimerWindow() {
        panel?.orderOut(nil)
    }

    private func getOrCreatePanel() -> NSPanel {
        if let panel {
            return panel
        }

        let panel = createPanel()
        self.panel = panel
        return panel
    }

    private func createPanel() -> NSPanel {
        let panel = TimerPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 480),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        panel.title = "Timer"
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.animationBehavior = .utilityWindow
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = true
        panel.delegate = self

        if let timerContext, let notificationsContext {
            let hostingController = NSHostingController(
                rootView: ContentView()
                    .environment(timerContext)
                    .environment(notificationsContext)
            )
            panel.contentViewController = hostingController
            panel.setContentSize(hostingController.view.fittingSize)
        }

        // Only position the window ourselves if the user hasn't previously
        // moved it
        if let savedFrame = UserDefaults.standard.string(forKey: Self.userFrameDefaultsKey) {
            panel.setFrame(NSRectFromString(savedFrame), display: false)
        } else {
            positionAtTopRightOfScreen(panel)
        }

        return panel
    }

    // MARK: NSWindowDelegate

    func windowDidMove(_ notification: Notification) {
        guard let panel = notification.object as? NSPanel, panel === self.panel else {
            return
        }

        UserDefaults.standard.set(
            NSStringFromRect(panel.frame),
            forKey: Self.userFrameDefaultsKey
        )
    }

    private func positionAtTopRightOfScreen(_ panel: NSPanel) {
        let screen = panel.screen ?? NSScreen.main
        guard let visibleFrame = screen?.visibleFrame else {
            return
        }

        let margin: CGFloat = 10
        let origin = NSPoint(
            x: visibleFrame.maxX - panel.frame.width - margin,
            y: visibleFrame.maxY - panel.frame.height - margin
        )
        panel.setFrameOrigin(origin)
    }
}
