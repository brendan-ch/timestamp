//
//  WindowDragBarView.swift
//  Timestamp
//
//  Created by Brendan Chen on 2026.12.02.
//

import SwiftUI

/// The slim bar at the top of the timer window which contains the close (X)
/// button and can be dragged to move the window. It is separated from the
/// rest of the content by an underline.
///
/// The window is borderless, so it has no standard title bar; the bar serves
/// as a custom one. The area of the bar next to the button is a drag surface
/// with a `WindowDragGesture`, which hands the drag over to the Window
/// Server. The gesture is not attached to the whole bar so that the close
/// button keeps receiving clicks.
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
            
            Color.clear
                .contentShape(Rectangle())
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .gesture(WindowDragGesture())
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

#Preview {
    WindowDragBarView()
        .frame(width: 320)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
}
