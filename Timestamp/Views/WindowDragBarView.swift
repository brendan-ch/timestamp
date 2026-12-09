//
//  WindowDragBarView.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.12.02.
//

import AppKit
import SwiftUI

/// The slim bar at the top of the timer window which contains the close (X)
/// button and can be dragged to move the window. It is separated from the
/// rest of the content by an underline.
///
/// The window is borderless, so it has no standard title bar; the bar serves
/// as a custom one. The area of the bar next to the button is a drag surface
/// which moves the window itself. The drag surface is not attached to the
/// whole bar so that the close button keeps receiving clicks.
struct WindowDragBarView: View {
    var body: some View {
        HStack(spacing: 0) {
            Button {
                TimerWindowController.shared.closeTimerWindow()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close window")
            .padding(.horizontal, 10)
            
            WindowDragSurface()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(height: 26)
        .background(alignment: .bottom) {
            Rectangle()
                .fill(Color(nsColor: .separatorColor))
                .frame(height: 1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Window drag bar")
    }
}

struct WindowDragSurface: NSViewRepresentable {
    func makeNSView(context: Context) -> WindowDragView {
        WindowDragView()
    }

    func updateNSView(_ nsView: WindowDragView, context: Context) {}
}

final class WindowDragView: NSView {
    private static let dragBarHeight: CGFloat = 26

    private var pressLocation: NSPoint?

    override var mouseDownCanMoveWindow: Bool {
        false
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
        true
    }

    override func mouseDown(with event: NSEvent) {
        pressLocation = event.locationInWindow
    }

    override func mouseDragged(with event: NSEvent) {
        guard let window, let pressLocation else { return }
        window.setFrameOrigin(clampedDragOrigin(
            candidate: NSPoint(
                x: window.frame.origin.x + event.locationInWindow.x - pressLocation.x,
                y: window.frame.origin.y + event.locationInWindow.y - pressLocation.y
            ),
            windowFrame: window.frame
        ))
    }

    override func mouseUp(with event: NSEvent) {
        pressLocation = nil
    }

    private func clampedDragOrigin(candidate: NSPoint, windowFrame: NSRect) -> NSPoint {
        let reachable = NSScreen.screens.reduce(NSRect.zero) { $0.union($1.visibleFrame) }
        guard !reachable.isNull else { return candidate }

        var origin = candidate
        let retainedWidth = min(Self.dragBarHeight, windowFrame.width)
        let retainedHeight = min(Self.dragBarHeight, windowFrame.height)

        let horizontalOverlap = min(candidate.x + windowFrame.width, reachable.maxX)
            - max(candidate.x, reachable.minX)
        if horizontalOverlap < retainedWidth {
            if candidate.x < reachable.minX {
                origin.x = reachable.minX + retainedWidth - windowFrame.width
            } else {
                origin.x = reachable.maxX - retainedWidth
            }
        }

        let barBottom = candidate.y + windowFrame.height - Self.dragBarHeight
        let barTop = candidate.y + windowFrame.height
        let verticalOverlap = min(barTop, reachable.maxY) - max(barBottom, reachable.minY)
        if verticalOverlap < retainedHeight {
            if barBottom < reachable.minY {
                origin.y = reachable.minY + retainedHeight - windowFrame.height
            } else {
                origin.y = reachable.maxY - retainedHeight - windowFrame.height + Self.dragBarHeight
            }
        }

        return origin
    }
}

#Preview {
    WindowDragBarView()
        .frame(width: 320)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
}
