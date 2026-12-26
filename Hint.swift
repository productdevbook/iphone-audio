//
//  Hint.swift
//  iPhone Audio
//
//  Created by productdevbook (https://productdevbook.com).
//  Copyright (c) 2026 productdevbook. Licensed under the MIT License.
//

import Cocoa
import SwiftUI

final class EnableHint {
    private var panel: NSPanel?
    private var timer: Timer?
    private var placedOrigin: NSPoint?
    private let panelSize = NSSize(width: 300, height: 320)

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
        let host = NSHostingView(rootView: HintPanelView())
        host.sizingOptions = []
        host.frame = NSRect(origin: .zero, size: panelSize)
        panel.contentView = host
        self.panel = panel
        placedOrigin = panel.frame.origin
        placePanel(panel)
        panel.orderFrontRegardless()
        timer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in self?.update() }
    }

    func hide() {
        timer?.invalidate()
        timer = nil
        panel?.close()
        panel = nil
    }

    private func update() {
        guard let panel else { return }
        if !panel.isVisible { hide(); return }
        placePanel(panel)
    }

    private func placePanel(_ panel: NSPanel) {
        guard placedOrigin == panel.frame.origin else {
            placedOrigin = nil
            return
        }
        let size = panel.frame.size
        let target = AudioMIDISetup.windowFrame()
        let screen = target.flatMap { rect in NSScreen.screens.first { $0.frame.intersects(rect) } }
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
        panel.setFrameOrigin(NSPoint(x: x, y: y))
        placedOrigin = panel.frame.origin
    }
}

struct HintPanelView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Turn on iPhone audio").font(.headline)
            Illustration()
            Text("In Audio MIDI Setup, click **Enable** under your iPhone on the left.")
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
            Text("Unlock your iPhone and make sure it trusts this Mac.")
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                            .scaleEffect(reduceMotion ? 1 : (pulse ? 1.12 : 0.95))
                            .opacity(reduceMotion ? 1 : (pulse ? 0.2 : 1))
                            .animation(reduceMotion ? nil : .easeOut(duration: 1).repeatForever(autoreverses: false), value: pulse)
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
        .onAppear { pulse = true }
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
