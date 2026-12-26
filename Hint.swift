//
//  Hint.swift
//  iPhone Audio
//
//  Created by productdevbook (https://productdevbook.com).
//  Copyright (c) 2026 productdevbook. Licensed under the MIT License.
//

import ApplicationServices
import Cocoa
import SwiftUI

// MARK: - Finding the "Enable" button in Audio MIDI Setup

/// Uses Accessibility to find where the "Enable" button in Audio MIDI Setup is on screen.
enum EnableButtonLocator {
    private static let titles: Set<String> = ["enable", "etkinleştir", "aktivieren"]
    private struct SearchFailed: Error {}

    static var isTrusted: Bool { AXIsProcessTrusted() }

    static func requestTrust() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        _ = AXIsProcessTrustedWithOptions([key: true] as CFDictionary)
    }

    /// The button's frame in Cocoa coordinates, or nil.
    static func frame(pid: pid_t, primaryTop: CGFloat) throws -> NSRect? {
        guard let windows = try attribute(AXUIElementCreateApplication(pid), kAXWindowsAttribute) as? [AXUIElement] else { return nil }
        var match: AXUIElement?
        for window in windows {
            try find(in: window, depth: 0, match: &match)
        }
        var origin = CGPoint.zero
        var size = CGSize.zero
        guard let button = match,
              let position = try attribute(button, kAXPositionAttribute), let extent = try attribute(button, kAXSizeAttribute),
              CFGetTypeID(position) == AXValueGetTypeID(), CFGetTypeID(extent) == AXValueGetTypeID(),
              AXValueGetValue(position as! AXValue, .cgPoint, &origin),
              AXValueGetValue(extent as! AXValue, .cgSize, &size), size.width > 0, size.height > 0 else { return nil }
        // AX: top-left origin; Cocoa: bottom-left origin.
        return NSRect(x: origin.x, y: primaryTop - origin.y - size.height, width: size.width, height: size.height)
    }

    private static func find(in element: AXUIElement, depth: Int, match: inout AXUIElement?) throws {
        guard depth < 14, let children = try attribute(element, kAXChildrenAttribute) as? [AXUIElement] else { return }
        for child in children {
            if try attribute(child, kAXRoleAttribute) as? String == kAXButtonRole as String,
               let title = try attribute(child, kAXTitleAttribute) as? String, titles.contains(title.lowercased()) {
                guard match == nil else { throw SearchFailed() }
                match = child
            }
            try find(in: child, depth: depth + 1, match: &match)
        }
    }

    private static func attribute(_ element: AXUIElement, _ name: String) throws -> AnyObject? {
        guard AXUIElementSetMessagingTimeout(element, 0.2) == .success else { throw SearchFailed() }
        var value: AnyObject?
        let status = AXUIElementCopyAttributeValue(element, name as CFString, &value)
        if status == .cannotComplete { throw SearchFailed() }
        return status == .success ? value : nil
    }
}

// MARK: - Hint

/// While iPhone audio is off: shows an illustrated panel next to Audio MIDI Setup and, with
/// Accessibility access, marks the "Enable" button with a ring and an arrow.
final class EnableHint {
    private var panel: NSPanel?
    private var pointer: NSWindow?
    private var timer: Timer?
    private var searching = false
    private var placedOrigin: NSPoint?
    private let model = HintModel()
    private let panelSize = NSSize(width: 300, height: 320)
    private let pointerSize = NSSize(width: 230, height: 64)

    var isShown: Bool { panel != nil }

    func show() {
        guard panel == nil else { return }
        let panel = NSPanel(contentRect: NSRect(origin: .zero, size: panelSize),
                            styleMask: [.titled, .closable, .nonactivatingPanel, .utilityWindow],
                            backing: .buffered, defer: false)
        panel.title = "iPhone Audio"
        panel.level = .floating
        panel.isReleasedWhenClosed = false
        panel.hidesOnDeactivate = false
        panel.contentView = hosting(HintPanelView(model: model, requestTrust: EnableButtonLocator.requestTrust), size: panelSize)
        self.panel = panel

        let pointer = NSWindow(contentRect: NSRect(origin: .zero, size: pointerSize), styleMask: .borderless,
                               backing: .buffered, defer: false)
        pointer.level = .statusBar
        pointer.isOpaque = false
        pointer.backgroundColor = .clear
        pointer.hasShadow = false
        pointer.ignoresMouseEvents = true
        pointer.contentView = hosting(PointerView(), size: pointerSize)
        self.pointer = pointer

        placedOrigin = panel.frame.origin
        placePanel(panel, avoiding: nil)
        panel.orderFrontRegardless()
        timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in self?.update() }
        update()
    }

    func hide() {
        timer?.invalidate()
        timer = nil
        panel?.close()
        pointer?.orderOut(nil)
        panel = nil
        pointer = nil
        searching = false
        model.pointing = false
    }

    private func update() {
        guard let panel else { return }
        if !panel.isVisible { hide(); return } // closed by the user
        guard !searching else { return }
        model.trusted = EnableButtonLocator.isTrusted
        guard model.trusted,
              let pid = NSRunningApplication.runningApplications(withBundleIdentifier: AudioMIDISetup.bundleID).first?.processIdentifier,
              let primaryTop = NSScreen.screens.first?.frame.maxY else {
            updatePointer(nil)
            return
        }
        searching = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let button = try? EnableButtonLocator.frame(pid: pid, primaryTop: primaryTop)
            DispatchQueue.main.async { [weak self] in
                guard let self, self.panel === panel else { return }
                self.searching = false
                guard panel.isVisible else { return }
                self.updatePointer(button)
            }
        }
    }

    private func updatePointer(_ button: NSRect?) {
        guard let panel, let pointer else { return }
        placePanel(panel, avoiding: button)
        if let button {
            // The ring surrounds the button; the arrow and label sit to its right.
            let ringWidth = button.width + 16
            pointer.setFrame(NSRect(x: button.minX - 8, y: button.midY - pointerSize.height / 2,
                                    width: ringWidth + 200, height: pointerSize.height), display: true)
            let ring = CGSize(width: ringWidth, height: button.height + 12)
            if let host = pointer.contentView as? NSHostingView<PointerView>, host.rootView.ring != ring {
                host.rootView = PointerView(ring: ring)
            }
            pointer.orderFrontRegardless()
            model.pointing = true
        } else {
            pointer.orderOut(nil)
            model.pointing = false
        }
    }

    /// Places the panel to the right of the Audio MIDI Setup window, or to its left if there is no room.
    private func placePanel(_ panel: NSPanel, avoiding button: NSRect?) {
        guard placedOrigin == panel.frame.origin else {
            placedOrigin = nil
            return
        }
        let size = panel.frame.size
        let target = AudioMIDISetup.windowFrame()
        let screen = (button ?? target).flatMap { rect in NSScreen.screens.first { $0.frame.intersects(rect) } }
        guard let screen = screen ?? NSScreen.main else { return }
        let visible = screen.visibleFrame
        let right = visible.maxX - size.width
        let top = visible.maxY - size.height
        var x = visible.midX - size.width / 2
        var y = top - 40
        if let target {
            x = target.maxX + 12
            if x > right { x = target.minX - size.width - 12 }
            if x < visible.minX || x > right { x = right }
            y = min(max(target.maxY - size.height, visible.minY), top)
        }
        if let button, NSRect(x: x, y: y, width: size.width, height: size.height).intersects(button) {
            x = button.midX < visible.midX ? right : visible.minX
            if NSRect(x: x, y: y, width: size.width, height: size.height).intersects(button) {
                y = button.midY < visible.midY ? top : visible.minY
            }
        }
        panel.setFrameOrigin(NSPoint(x: x, y: y))
        placedOrigin = panel.frame.origin
    }

    private func hosting<V: View>(_ view: V, size: NSSize) -> NSHostingView<V> {
        let host = NSHostingView(rootView: view)
        host.sizingOptions = []
        host.frame = NSRect(origin: .zero, size: size)
        return host
    }
}

final class HintModel: ObservableObject {
    @Published var trusted = false
    @Published var pointing = false
}

// MARK: - Views

struct HintPanelView: View {
    @ObservedObject var model: HintModel
    let requestTrust: () -> Void

    var body: some View {
        let instruction: LocalizedStringKey = model.pointing
            ? "Click the highlighted **Enable** button."
            : "In Audio MIDI Setup, click **Enable** under your iPhone on the left."
        VStack(alignment: .leading, spacing: 6) {
            Text("Turn on iPhone audio").font(.headline)
            Illustration()
            Text(instruction)
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
            if !model.trusted {
                Button("Point It Out for Me", action: requestTrust)
                Text("Needs Accessibility access so the button can be found on screen.")
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Text("This closes on its own once audio is on.")
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(width: 300, height: 320, alignment: .topLeading)
    }
}

/// A simple drawing of the iPhone row in Audio MIDI Setup with the "Enable" button highlighted.
struct Illustration: View {
    @State private var pulse = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            row(icon: "headphones", name: "EarPods", detail: "0 in / 2 out", dimmed: true)
            Divider().opacity(0.4)
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "iphone").font(.system(size: 22)).frame(width: 26)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your iPhone").font(.system(size: 12, weight: .semibold))
                    ZStack {
                        Capsule().stroke(Color.accentColor, lineWidth: 3)
                            .frame(width: 84, height: 28)
                            .scaleEffect(pulse ? 1.12 : 0.95)
                            .opacity(pulse ? 0.2 : 1)
                        Text("Enable").font(.system(size: 11, weight: .medium))
                            .padding(.horizontal, 10).padding(.vertical, 3)
                            .background(Capsule().fill(Color.primary.opacity(0.12)))
                    }
                }
                Image(systemName: "cursorarrow").font(.system(size: 18))
                    .offset(x: -24, y: 26)
                Spacer()
            }
            .padding(6)
            .background(RoundedRectangle(cornerRadius: 6).fill(Color.accentColor.opacity(0.12)))
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.primary.opacity(0.05)))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.primary.opacity(0.1)))
        .onAppear { withAnimation(.easeOut(duration: 1).repeatForever(autoreverses: false)) { pulse = true } }
    }

    private func row(icon: String, name: String, detail: LocalizedStringKey, dimmed: Bool) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).font(.system(size: 16)).frame(width: 26)
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.system(size: 12))
                Text(detail).font(.system(size: 10)).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(6)
        .opacity(dimmed ? 0.5 : 1)
    }
}

/// Ring, arrow and label drawn over the real "Enable" button.
struct PointerView: View {
    var ring = CGSize(width: 70, height: 30)
    @State private var bounce = false

    var body: some View {
        HStack(spacing: 4) {
            RoundedRectangle(cornerRadius: ring.height / 2)
                .stroke(Color.accentColor, lineWidth: 3)
                .frame(width: ring.width, height: ring.height)
                .shadow(color: Color.accentColor.opacity(0.8), radius: bounce ? 8 : 2)
            Image(systemName: "arrowshape.left.fill")
                .font(.system(size: 24))
                .foregroundStyle(Color.accentColor)
                .offset(x: bounce ? 0 : 8)
            Text("Click Enable")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Capsule().fill(Color.accentColor))
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .onAppear { withAnimation(.easeInOut(duration: 0.6).repeatForever()) { bounce = true } }
    }
}
