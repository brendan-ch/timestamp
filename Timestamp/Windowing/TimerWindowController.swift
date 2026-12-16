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

    /// Distributed notification asking the running copy to show the timer
    /// window, posted by a duplicate copy before it exits.
    static let showTimerDistributedNotificationName = Notification.Name(
        "dev.bchen.Clockwise.showTimer"
    )

    private var timerContext: TimerContext?
    private var panel: NSPanel?

    /// Provides the context which the timer window's content observes.
    /// Must be called before the first call to `showTimerWindow()`.
    func configure(timerContext: TimerContext) {
        self.timerContext = timerContext
        observeShowTimerRequests()
    }

    /// Shows the timer window when a duplicate copy defers to this one.
    private func observeShowTimerRequests() {
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(showTimerRequested(_:)),
            name: Self.showTimerDistributedNotificationName,
            object: nil
        )
    }

    @objc private func showTimerRequested(_ notification: Notification) {
        showTimerWindow()
    }

    /// Brings the timer window to the front, creating it if necessary.
    func showTimerWindow() {
        let panel = getOrCreatePanel()

        panel.makeKeyAndOrderFront(nil)
        // Also needed for showing while the app is inactive (e.g. when the
        // user clicks a notification while another app is frontmost)
        panel.orderFrontRegardless()
        activateApp()
    }

    /// Makes this app the active app so the panel receives keyboard input.
    ///
    /// `NSApp.activate()` only *requests* activation, and the system denies
    /// the request whenever the user is not interacting with this app:
    /// launching from the login item, the show-timer handoff from a
    /// duplicate copy, and a notification click which resolves to another
    /// copy all leave the panel visible but without focus.
    /// `NSRunningApplication.activate(options:)` is the non-deprecated
    /// equivalent of `NSApp.activate(ignoringOtherApps: true)`.
    private func activateApp() {
        _ = NSRunningApplication.current.activate(
            options: [.activateIgnoringOtherApps]
        )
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

    /// Closes the focused window: the timer panel when it is key, otherwise
    /// whatever other window is key (e.g. the settings window).
    ///
    /// Used by the ⌘W menu item so that other windows keep their standard
    /// close shortcut.
    func closeFocusedWindow() {
        if panel === NSApp.keyWindow {
            closeTimerWindow()
        } else {
            NSApp.keyWindow?.performClose(nil)
        }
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
        guard let timerContext else {
            preconditionFailure("TimerWindowController must be configured before creating the timer panel")
        }

        let panel = TimerPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 480),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        panel.title = "Timer"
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

        let hostingController = NSHostingController(
            rootView: ContentView()
                .environment(timerContext)
        )
        hostingController.sizingOptions = .preferredContentSize
        panel.contentViewController = hostingController
        panel.setContentSize(hostingController.view.fittingSize)

        // Keep the panel hugging its content when the content height changes
        hostingController.addObserver(
            self,
            forKeyPath: "preferredContentSize",
            options: [.new],
            context: nil
        )

        // Only position the window ourselves if the user hasn't previously
        // moved it
        if let savedFrame = UserDefaults.standard.string(forKey: Self.userFrameDefaultsKey) {
            let frame = NSRectFromString(savedFrame)
            // Guard against restoring a frame which is off-screen (e.g. the
            // display it was saved on is no longer connected)
            if frame.width > 0, frame.height > 0, NSScreen.screens.contains(where: { $0.frame.intersects(frame) }) {
                panel.setFrame(frame, display: false)
            } else {
                positionAtTopRightOfScreen(panel)
            }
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

    // MARK: NSKeyValueObserving

    override func observeValue(
        forKeyPath keyPath: String?,
        of object: Any?,
        change: [NSKeyValueChangeKey: Any]?,
        context: UnsafeMutableRawPointer?
    ) {
        if keyPath == "preferredContentSize",
           let panel,
           let hostingController = panel.contentViewController as? NSHostingController<ContentView>,
           panel.contentView?.frame.size != hostingController.preferredContentSize {
            panel.setContentSize(hostingController.preferredContentSize)
        } else {
            super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
        }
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
