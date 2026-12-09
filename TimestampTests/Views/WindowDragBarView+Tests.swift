//
//  WindowDragBarView+Tests.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.12.08.
//

import AppKit
import SwiftUI
import Testing
@testable import Timestamp

@MainActor
struct WindowDragBarViewTests {
    @Test("dragging the drag surface moves the window")
    func draggingDragSurfaceMovesWindow() throws {
        let (panel, dragView) = makePanelWithDragBar()
        let point = centerPoint(of: dragView)

        #expect(panel.contentView?.hitTest(point) === dragView)

        let startOrigin = panel.frame.origin
        dragView.mouseDown(with: mouseEvent(.leftMouseDown, at: point, in: panel))
        dragView.mouseDragged(with: mouseEvent(.leftMouseDragged, at: offset(point, dx: 40, dy: 6), in: panel))
        #expect(panel.frame.origin == offset(startOrigin, dx: 40, dy: 6))

        dragView.mouseDragged(with: mouseEvent(.leftMouseDragged, at: offset(point, dx: 20, dy: 6), in: panel))
        dragView.mouseUp(with: mouseEvent(.leftMouseUp, at: offset(point, dx: 20, dy: 6), in: panel))
        #expect(panel.frame.origin == offset(startOrigin, dx: 60, dy: 12))
    }

    @Test("clicking the drag surface without moving does not move the window")
    func clickingDragSurfaceDoesNotMoveWindow() throws {
        let (panel, dragView) = makePanelWithDragBar()
        let point = centerPoint(of: dragView)

        let startOrigin = panel.frame.origin
        dragView.mouseDown(with: mouseEvent(.leftMouseDown, at: point, in: panel))
        dragView.mouseUp(with: mouseEvent(.leftMouseUp, at: point, in: panel))

        #expect(panel.frame.origin == startOrigin)
    }

    @Test("dragging far off-screen keeps the drag bar reachable")
    func draggingFarOffScreenKeepsDragBarReachable() throws {
        let reachable = NSScreen.screens.reduce(NSRect.zero) { $0.union($1.visibleFrame) }
        guard !reachable.isNull else {
            return
        }
        let (panel, dragView) = makePanelWithDragBar()
        let point = centerPoint(of: dragView)

        dragView.mouseDown(with: mouseEvent(.leftMouseDown, at: point, in: panel))
        dragView.mouseDragged(with: mouseEvent(.leftMouseDragged, at: offset(point, dx: 100_000, dy: 100_000), in: panel))
        #expect(panel.frame.origin.x == reachable.maxX - 26)
        #expect(panel.frame.origin.y == reachable.maxY - panel.frame.height)

        dragView.mouseUp(with: mouseEvent(.leftMouseUp, at: offset(point, dx: 100_000, dy: 100_000), in: panel))

        dragView.mouseDown(with: mouseEvent(.leftMouseDown, at: point, in: panel))
        dragView.mouseDragged(with: mouseEvent(.leftMouseDragged, at: offset(point, dx: -200_000, dy: -200_000), in: panel))
        #expect(panel.frame.origin.x == reachable.minX + 26 - panel.frame.width)
        #expect(panel.frame.origin.y == reachable.minY + 26 - panel.frame.height)

        let bar = NSRect(
            x: panel.frame.origin.x,
            y: panel.frame.origin.y + panel.frame.height - 26,
            width: panel.frame.width,
            height: 26
        )
        let overlap = bar.intersection(reachable)
        #expect(overlap.width >= 26)
        #expect(overlap.height >= 26)
    }

    @Test("drag surface hands off drags to its own tracking")
    func dragSurfaceDoesNotDelegateWindowDragging() throws {
        let (_, dragView) = makePanelWithDragBar()

        #expect(!dragView.mouseDownCanMoveWindow)
        #expect(dragView.acceptsFirstMouse(for: nil))
    }

    private func makePanelWithDragBar() -> (NSPanel, WindowDragView) {
        let panel = TimerPanel(
            contentRect: NSRect(x: 0, y: 0, width: 320, height: 26),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        panel.isMovableByWindowBackground = true
        panel.isReleasedWhenClosed = false
        panel.setFrameOrigin(NSPoint(x: 500, y: 500))

        let hostingView = NSHostingView(rootView: WindowDragBarView().frame(width: 320))
        panel.contentView = hostingView
        hostingView.frame = NSRect(origin: .zero, size: panel.frame.size)
        hostingView.layoutSubtreeIfNeeded()
        hostingView.layout()

        guard let dragView = findDragView(in: hostingView), !dragView.bounds.isEmpty else {
            fatalError("Could not locate the drag surface in the hosted view tree")
        }
        return (panel, dragView)
    }

    private func centerPoint(of dragView: WindowDragView) -> NSPoint {
        dragView.convert(
            NSPoint(x: dragView.bounds.midX, y: dragView.bounds.midY),
            to: nil
        )
    }

    private func offset(_ point: NSPoint, dx: CGFloat, dy: CGFloat) -> NSPoint {
        NSPoint(x: point.x + dx, y: point.y + dy)
    }

    private func findDragView(in view: NSView) -> WindowDragView? {
        if let view = view as? WindowDragView {
            return view
        }
        for subview in view.subviews {
            if let found = findDragView(in: subview) {
                return found
            }
        }
        return nil
    }

    private func mouseEvent(_ type: NSEvent.EventType, at location: NSPoint, in panel: NSPanel) -> NSEvent {
        NSEvent.mouseEvent(
            with: type,
            location: location,
            modifierFlags: [],
            timestamp: 0,
            windowNumber: panel.windowNumber,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: 0
        )!
    }
}
