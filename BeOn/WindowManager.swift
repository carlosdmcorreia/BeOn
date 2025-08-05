//
//  WindowManager.swift
//  BeOn
//
//  Created by Carlos Correia on 05/08/2025.
//

import SwiftUI
import AppKit

import SwiftUI
import AppKit

final class WindowManager {
    static func openWindowWithControls<V: View>(_ content: @escaping () -> V) {
        let hostingController = NSHostingController(rootView: content())

        let window = NSWindow(
            contentRect: NSScreen.main?.frame ?? .zero,
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )

        window.title = "Focus Timer"
        window.isReleasedWhenClosed = false
        window.center()
        window.setFrameAutosaveName("FullscreenTimer")
        window.contentView = hostingController.view
        window.makeKeyAndOrderFront(nil)
        window.collectionBehavior = [.fullScreenPrimary, .canJoinAllSpaces]
    }
}
