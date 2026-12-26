//
//  main.swift
//  iPhone Audio
//
//  Created by productdevbook (https://productdevbook.com).
//  Copyright (c) 2026 productdevbook. Licensed under the MIT License.
//

import AVFoundation
import AudioToolbox
import Cocoa
import CoreAudio
import IOKit
import Network
import ServiceManagement
import SystemConfiguration
import os

// MARK: - Core Audio devices

struct AudioDevice: Hashable {
    let id: AudioDeviceID
    let uid: String
    let name: String
    let inputs: Int
    let outputs: Int
    let isUSB: Bool
}

enum CoreAudioDevices {
    static func all() -> [AudioDevice]? {
        var addr = address(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size) == noErr else { return nil }
        guard size > 0 else { return [] }
        var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
        guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &ids) == noErr else { return nil }
        return ids.compactMap { id in
            guard let name = string(id, kAudioObjectPropertyName),
                  let uid = string(id, kAudioDevicePropertyDeviceUID) else { return nil }
            let alive = integer(id, kAudioDevicePropertyDeviceIsAlive) == 1
            return AudioDevice(id: id, uid: uid, name: name,
                               inputs: alive ? channels(id, kAudioObjectPropertyScopeInput) : 0,
                               outputs: alive ? channels(id, kAudioObjectPropertyScopeOutput) : 0,
                               isUSB: integer(id, kAudioDevicePropertyTransportType) == kAudioDeviceTransportTypeUSB)
        }
    }

    static func defaultOutput() -> AudioDeviceID? {
        var addr = address(kAudioHardwarePropertyDefaultOutputDevice)
        var id = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &addr, 0, nil, &size, &id)
        return status == noErr && id != 0 ? id : nil
    }

    static func isAvailable(_ device: AudioDevice) -> Bool {
        integer(device.id, kAudioDevicePropertyDeviceIsAlive) == 1
            && string(device.id, kAudioDevicePropertyDeviceUID) == device.uid
    }

    /// Called when a device is added or removed, or the default output changes.
    static func onChange(_ block: @escaping () -> Void) -> Bool {
        var registered = true
        for selector in [kAudioHardwarePropertyDevices, kAudioHardwarePropertyDefaultOutputDevice] {
            var addr = address(selector)
            let status = AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &addr, .main) { _, _ in block() }
            if status != noErr { registered = false }
        }
        return registered
    }

    private static func address(_ selector: AudioObjectPropertySelector,
                                scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    private static func string(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector) -> String? {
        var addr = address(selector)
        var value: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(id, &addr, 0, nil, &size, &value) == noErr, let value else { return nil }
        return value.takeRetainedValue() as String
    }

    private static func integer(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector) -> UInt32 {
        var addr = address(selector)
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectGetPropertyData(id, &addr, 0, nil, &size, &value) == noErr ? value : 0
    }

    private static func channels(_ id: AudioObjectID, _ scope: AudioObjectPropertyScope) -> Int {
        var addr = address(kAudioDevicePropertyStreamConfiguration, scope: scope)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(id, &addr, 0, nil, &size) == noErr, size > 0 else { return 0 }
        let raw = UnsafeMutableRawPointer.allocate(byteCount: Int(size), alignment: 16)
        defer { raw.deallocate() }
        guard AudioObjectGetPropertyData(id, &addr, 0, nil, &size, raw) == noErr else { return 0 }
        let list = UnsafeMutableAudioBufferListPointer(raw.assumingMemoryBound(to: AudioBufferList.self))
        return list.reduce(0) { $0 + Int($1.mNumberChannels) }
    }
}

// MARK: - iPhone on USB

enum USBDevices {
    /// Is an iPhone or iPad plugged in over USB?
    static func appleMobileConnected(where matches: (io_service_t) -> Bool = { _ in true }) -> Bool {
        var iterator: io_iterator_t = 0
        guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOUSBHostDevice"), &iterator) == KERN_SUCCESS else {
            return false
        }
        defer { IOObjectRelease(iterator) }
        while case let service = IOIteratorNext(iterator), service != 0 {
            defer { IOObjectRelease(service) }
            let vendor = IORegistryEntryCreateCFProperty(service, "idVendor" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? Int
            let name = IORegistryEntryCreateCFProperty(service, "USB Product Name" as CFString, kCFAllocatorDefault, 0)?
                .takeRetainedValue() as? String
            if vendor == 0x05AC, let name, name.hasPrefix("iPhone") || name.hasPrefix("iPad"), matches(service) {
                return true
            }
        }
        return false
    }

    static func isSharingInternet() -> Bool {
        appleMobileConnected { device in
            var iterator: io_iterator_t = 0
            let options = IOOptionBits(kIORegistryIterateRecursively)
            guard IORegistryEntryCreateIterator(device, kIOServicePlane, options, &iterator) == KERN_SUCCESS else {
                return false
            }
            defer { IOObjectRelease(iterator) }
            while case let entry = IOIteratorNext(iterator), entry != 0 {
                defer { IOObjectRelease(entry) }
                guard IOObjectConformsTo(entry, "IONetworkInterface") != 0,
                      let bsd = IORegistryEntryCreateCFProperty(entry, kIOBSDNameKey as CFString, kCFAllocatorDefault, 0)?
                        .takeRetainedValue() as? String else { continue }
                if hasNonLinkLocalIPv4(bsd) { return true }
            }
            return false
        }
    }

    private static func hasNonLinkLocalIPv4(_ bsd: String) -> Bool {
        let key = SCDynamicStoreKeyCreateNetworkInterfaceEntity(nil, kSCDynamicStoreDomainState, bsd as CFString, kSCEntNetIPv4)
        guard let state = SCDynamicStoreCopyValue(nil, key) as? [String: Any],
              let addresses = state[kSCPropNetIPv4Addresses as String] as? [String] else { return false }
        return addresses.contains { IPv4Address($0)?.isLinkLocal == false }
    }
}

// MARK: - Audio MIDI Setup

/// The iPhone's audio device appears after clicking "Enable" under the iPhone in Audio MIDI Setup.
enum AudioMIDISetup {
    static let bundleID = "com.apple.audio.AudioMIDISetup"

    static func open(_ completion: @escaping (String?) -> Void) {
        guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) else {
            completion(String(localized: "Couldn't find Audio MIDI Setup"))
            return
        }
        NSWorkspace.shared.openApplication(at: url, configuration: NSWorkspace.OpenConfiguration()) { app, error in
            let message: String? = error?.localizedDescription ?? (app == nil ? String(localized: "Couldn't open Audio MIDI Setup") : nil)
            DispatchQueue.main.async { completion(message) }
        }
    }

    /// Quitting it may remove the device again, so only hide it.
    static func hide() {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first?.hide()
    }

    /// Frame of its main window in Cocoa coordinates. CGWindowList needs no permission.
    static func windowFrame() -> NSRect? {
        guard let pid = NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first?.processIdentifier,
              let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
                as? [[String: Any]],
              let primary = NSScreen.screens.first else { return nil }
        let rects = info.compactMap { window -> CGRect? in
            guard window[kCGWindowOwnerPID as String] as? pid_t == pid,
                  window[kCGWindowLayer as String] as? Int == 0,
                  let bounds = window[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: bounds), rect.width > 200 else { return nil }
            return rect
        }
        guard let rect = rects.max(by: { $0.width * $0.height < $1.width * $1.height }) else { return nil }
        // CG: top-left origin; Cocoa: bottom-left origin.
        return NSRect(x: rect.minX, y: primary.frame.maxY - rect.maxY, width: rect.width, height: rect.height)
    }
}

// MARK: - Buffer between the input and output engines

final class RingBuffer {
    private let channels: [UnsafeMutablePointer<Float>]
    private let capacity: Int
    private let sampleRate: Double
    private let lock = OSAllocatedUnfairLock()
    private var readIndex = 0
    private var available = 0
    private var chunk = 0
    private var primed = false

    init(channelCount: Int, sampleRate: Double) {
        self.sampleRate = sampleRate
        capacity = Int(sampleRate) // 1 second
        channels = (0..<channelCount).map { _ in
            let p = UnsafeMutablePointer<Float>.allocate(capacity: Int(sampleRate))
            p.initialize(repeating: 0, count: Int(sampleRate))
            return p
        }
    }

    deinit { channels.forEach { $0.deallocate() } }

    func write(_ buffer: AVAudioPCMBuffer) {
        guard let src = buffer.floatChannelData else { return }
        let n = min(Int(buffer.frameLength), capacity)
        let srcChannels = Int(buffer.format.channelCount)
        let stride = buffer.stride
        lock.withLock {
            chunk = n
            var w = (readIndex + available) % capacity
            for i in 0..<n {
                for c in channels.indices {
                    channels[c][w] = src[min(c, srcChannels - 1)][i * stride]
                }
                w = (w + 1) % capacity
            }
            available += n
            // Drop old samples if latency builds up.
            let maxFill = max(Int(sampleRate * 0.15), chunk * 3)
            if available > maxFill {
                let keep = max(Int(sampleRate * 0.05), chunk + chunk / 2)
                readIndex = (readIndex + available - keep) % capacity
                available = keep
            }
        }
    }

    func read(into list: UnsafeMutableAudioBufferListPointer, frames: Int) {
        lock.withLock {
            if !primed && available >= chunk + Int(sampleRate * 0.01) { primed = true }
            let n = primed ? min(frames, available) : 0
            for (c, ab) in list.enumerated() {
                guard let dst = ab.mData?.assumingMemoryBound(to: Float.self) else { continue }
                let src = channels[min(c, channels.count - 1)]
                var r = readIndex
                for i in 0..<n { dst[i] = src[r]; r = (r + 1) % capacity }
                for i in n..<frames { dst[i] = 0 }
            }
            readIndex = (readIndex + n) % capacity
            available -= n
            if n < frames { primed = false } // ran dry, refill first
        }
    }
}

final class InputMeter {
    private let peak = OSAllocatedUnfairLock<Float?>(initialState: nil)

    func setEnabled(_ enabled: Bool) {
        peak.withLock { $0 = enabled ? 0 : nil }
    }

    func measure(_ buffer: AVAudioPCMBuffer) {
        _ = peak.withLockIfAvailable { value in
            guard var maximum = value, let samples = buffer.floatChannelData else { return }
            let frames = Int(buffer.frameLength)
            let stride = buffer.stride
            for c in 0..<Int(buffer.format.channelCount) {
                for i in 0..<frames {
                    maximum = max(maximum, abs(samples[c][i * stride]))
                }
            }
            value = maximum
        }
    }

    func takePeak() -> Float {
        peak.withLock { value in
            guard let maximum = value else { return 0 }
            value = 0
            return maximum
        }
    }
}

// MARK: - Audio router

struct RouterError: LocalizedError {
    let errorDescription: String?
}

final class AudioRouter {
    private var inputEngine: AVAudioEngine?
    private var outputEngine: AVAudioEngine?
    private var observers: [NSObjectProtocol] = []
    private(set) var inputID: AudioDeviceID?
    private(set) var outputID: AudioDeviceID?
    private(set) var meter = InputMeter()
    var metering = false {
        didSet { meter.setEnabled(metering) }
    }
    var onConfigurationChange: (() -> Void)?

    var isRunning: Bool { inputEngine?.isRunning == true && outputEngine?.isRunning == true }

    var hasSelectedOutput: Bool {
        guard let unit = outputEngine?.outputNode.audioUnit, let outputID else { return false }
        var id = AudioDeviceID(0)
        var size = UInt32(MemoryLayout<AudioDeviceID>.size)
        return AudioUnitGetProperty(unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0,
                                    &id, &size) == noErr && id == outputID
    }

    func setVolume(_ percent: Int) {
        outputEngine?.mainMixerNode.outputVolume = Float(percent) / 100
    }

    func start(input: AudioDeviceID, output: AudioDevice, volume: Int) throws {
        stop()
        let inE = AVAudioEngine()
        let outE = AVAudioEngine()
        let ring: RingBuffer
        do {
            let inNode = inE.inputNode
            try setDevice(inNode.audioUnit, input, String(localized: "Couldn't select the input device"))
            // outputFormat can keep the previous device's format after switching; use the hardware format.
            let format = inNode.inputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                throw RouterError(errorDescription: String(localized: "Couldn't read the iPhone audio format"))
            }
            guard format.commonFormat == .pcmFormatFloat32,
                  let sourceFormat = AVAudioFormat(standardFormatWithSampleRate: format.sampleRate,
                                                   channels: format.channelCount) else {
                throw RouterError(errorDescription: String(localized: "Unsupported iPhone audio format"))
            }
            let outNode = outE.outputNode
            try setDevice(outNode.audioUnit, output.id, String(localized: "Couldn't select the output device"))
            let outputFormat = outNode.outputFormat(forBus: 0)
            guard outputFormat.sampleRate > 0, outputFormat.channelCount > 0 else {
                throw RouterError(errorDescription: String(localized: "Audio output unavailable"))
            }

            ring = RingBuffer(channelCount: Int(format.channelCount), sampleRate: format.sampleRate)
            meter = InputMeter()
            meter.setEnabled(metering)
            inNode.installTap(onBus: 0, bufferSize: 512, format: format) { [meter] buffer, _ in
                ring.write(buffer)
                meter.measure(buffer)
            }

            let source = AVAudioSourceNode(format: sourceFormat) { _, _, frameCount, list in
                ring.read(into: UnsafeMutableAudioBufferListPointer(list), frames: Int(frameCount))
                return noErr
            }
            outE.attach(source)
            outE.connect(source, to: outE.mainMixerNode, format: sourceFormat)

            outE.prepare()
            inE.prepare()
            inputEngine = inE
            outputEngine = outE
            outputID = output.id
            setVolume(volume)
            observers = [inE, outE].map { engine in
                NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange,
                                                       object: engine, queue: nil) { [weak self] _ in
                    DispatchQueue.main.async { [weak self] in
                        guard let self, self.inputID != nil, !self.isRunning || !self.hasSelectedOutput else { return }
                        self.stop()
                        self.onConfigurationChange?()
                    }
                }
            }
            try outE.start()
            guard hasSelectedOutput, CoreAudioDevices.isAvailable(output) else {
                throw RouterError(errorDescription: String(localized: "Couldn't select the output device"))
            }
            try inE.start()
        } catch {
            stop()
            throw error
        }

        inputID = input
    }

    func stop() {
        observers.forEach(NotificationCenter.default.removeObserver)
        observers = []
        outputEngine?.stop()
        inputEngine?.inputNode.removeTap(onBus: 0)
        inputEngine?.stop()
        inputEngine = nil
        outputEngine = nil
        inputID = nil
        outputID = nil
    }

    private func setDevice(_ unit: AudioUnit?, _ id: AudioDeviceID, _ message: String) throws {
        guard let unit else { throw RouterError(errorDescription: message) }
        var device = id
        let status = AudioUnitSetProperty(unit, kAudioOutputUnitProperty_CurrentDevice, kAudioUnitScope_Global, 0,
                                          &device, UInt32(MemoryLayout<AudioDeviceID>.size))
        if status != noErr { throw RouterError(errorDescription: "\(message) (\(status))") }
    }
}

// MARK: - Menu bar

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private enum EnablePrompt { case pending, shown, confirmedWhileSharing }

    private struct FailedStart {
        let inputID: AudioDeviceID
        let outputID: AudioDeviceID
        let devices: Set<AudioDevice>
        let message: String
        let delay: TimeInterval
        let retryAt: DispatchTime
    }

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let router = AudioRouter()
    private let defaults = UserDefaults.standard
    private var failedStart: FailedStart?
    private var setupError: String?
    private var setupRequest: UUID?
    private let hint = EnableHint()
    private var enablePrompt = EnablePrompt.pending

    private var enabled: Bool {
        get { defaults.object(forKey: "enabled") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "enabled") }
    }

    private var automaticSetup: Bool {
        get { defaults.object(forKey: "automaticSetup") as? Bool ?? true }
        set { defaults.set(newValue, forKey: "automaticSetup") }
    }

    private var volume: Int {
        get { min(100, max(0, defaults.object(forKey: "volume") as? Int ?? 100)) }
        set {
            defaults.set(newValue, forKey: "volume")
            router.setVolume(newValue)
        }
    }

    private var outputUID: String? { defaults.string(forKey: "outputUID") }
    private var outputName: String? { defaults.string(forKey: "outputName") ?? outputUID }

    private let statusLine = NSMenuItem()
    private let waitingLine = NSMenuItem()
    private let micLine = NSMenuItem()
    private let explanationLine = NSMenuItem()
    private lazy var playItem = item(String(localized: "Play iPhone Audio"), #selector(toggleEnabled))
    private lazy var permissionItem = item(String(localized: "Allow Microphone Access…"), #selector(allowMicrophoneAccess))
    private lazy var enableItem = item(String(localized: "Enable iPhone Audio…"), #selector(enableIPhoneAudio))
    private lazy var setupItem = item(String(localized: "Open Audio MIDI Setup on Connection"), #selector(toggleAutomaticSetup))
    private lazy var loginItem = item(String(localized: "Open at Login"), #selector(toggleLoginItem))
    private lazy var controls = AudioMenuView(volume: volume)
    private let outputMenu = NSMenu(title: String(localized: "Output"))
    private var meterTimer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let menu = NSMenu()
        menu.delegate = self
        menu.autoenablesItems = false
        outputMenu.autoenablesItems = false
        statusItem.menu = menu
        router.onConfigurationChange = { [weak self] in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self?.sync() }
        }
        let listening = CoreAudioDevices.onChange { [weak self] in
            guard let self else { return }
            if router.inputID != nil { sync() }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.sync() }
        }
        // Plugging in the iPhone doesn't always add an audio device, so check USB periodically.
        let timer = Timer(timeInterval: listening ? 2 : 1, repeats: true) { [weak self] _ in self?.sync() }
        RunLoop.main.add(timer, forMode: .default)
        RunLoop.main.add(timer, forMode: .eventTracking)
        sync()
    }

    func applicationWillTerminate(_ notification: Notification) {
        meterTimer?.invalidate()
        router.stop()
    }

    // MARK: State

    private func matchingInputs(_ devices: [AudioDevice]) -> [AudioDevice] {
        devices.filter {
            $0.isUSB && $0.inputs > 0 && ($0.name.localizedCaseInsensitiveContains("iPhone")
                || $0.name.localizedCaseInsensitiveContains("iPad"))
        }
    }

    private func resolveOutput(_ devices: [AudioDevice]) -> AudioDevice? {
        if let outputUID {
            let device = devices.first { $0.uid == outputUID && $0.outputs > 0 }
            if let device, device.name != outputName { defaults.set(device.name, forKey: "outputName") }
            return device
        }
        let id = CoreAudioDevices.defaultOutput()
        return devices.first { $0.id == id && $0.outputs > 0 }
    }

    private func stopPlayback() {
        failedStart = nil
        router.stop()
    }

    private func sync() {
        let connected = enabled && USBDevices.appleMobileConnected()
        guard let devices = (connected || meterTimer != nil) ? CoreAudioDevices.all() : [] else { return }
        defer {
            updateIcon()
            if meterTimer != nil { refreshMenu(devices, iPhoneOnUSB: connected) }
        }
        guard connected else {
            stopPlayback()
            setupRequest = nil
            setupError = nil
            enablePrompt = .pending
            hint.hide()
            return
        }
        let inputs = matchingInputs(devices)
        if inputs.isEmpty {
            stopPlayback()
            // Enabling Inter-Device Audio Mode in Audio MIDI Setup disables USB tethering.
            if USBDevices.isSharingInternet() {
                if enablePrompt == .shown {
                    hint.hide()
                    AudioMIDISetup.hide()
                    enablePrompt = .pending
                }
                return
            }
            if enablePrompt == .confirmedWhileSharing { enablePrompt = .shown }
            if automaticSetup && enablePrompt == .pending && setupError == nil {
                openAudioMIDISetup(automatic: true)
            }
            return
        }
        setupError = nil
        if hint.isShown {
            hint.hide()
            AudioMIDISetup.hide()
        }
        guard inputs.count == 1, let input = inputs.first, let output = resolveOutput(devices) else {
            stopPlayback()
            return
        }
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            if router.isRunning && router.inputID == input.id && router.outputID == output.id && router.hasSelectedOutput { return }
        case .notDetermined:
            stopPlayback()
            if automaticSetup { allowMicrophoneAccess() }
            return
        default:
            stopPlayback()
            return
        }

        // Only failed starts back off. A previously running route can restart immediately.
        var delay: TimeInterval = 2
        if let failure = failedStart, failure.inputID == input.id, failure.outputID == output.id,
           failure.devices == Set(devices) {
            guard DispatchTime.now() >= failure.retryAt else { return }
            delay = min(failure.delay * 2, 30)
        }
        do {
            try router.start(input: input.id, output: output, volume: volume)
            failedStart = nil
        } catch {
            failedStart = FailedStart(inputID: input.id, outputID: output.id, devices: Set(devices),
                                      message: error.localizedDescription, delay: delay, retryAt: .now() + delay)
        }
    }

    private func updateIcon() {
        let symbol: String
        let tip: String
        if !enabled {
            symbol = "iphone.slash"; tip = String(localized: "iPhone audio off")
        } else if router.isRunning {
            symbol = "iphone.radiowaves.left.and.right"; tip = String(localized: "Playing iPhone audio")
        } else {
            symbol = "iphone"; tip = String(localized: "Waiting for iPhone")
        }
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: tip)
        image?.isTemplate = true
        statusItem.button?.image = image
        statusItem.button?.appearsDisabled = enabled && !router.isRunning
        statusItem.button?.toolTip = tip
    }

    // MARK: Menu

    func menuNeedsUpdate(_ menu: NSMenu) {
        if menu.numberOfItems == 0 {
            micLine.title = String(localized: "No microphone is used. The orange mic icon")
            explanationLine.title = String(localized: "appears because macOS treats iPhone audio as input.")
            for line in [statusLine, waitingLine, micLine, explanationLine] {
                line.isEnabled = false
                menu.addItem(line)
            }
            menu.addItem(.separator())
            menu.addItem(playItem)
            menu.addItem(permissionItem)
            menu.addItem(enableItem)
            let audio = NSMenuItem()
            controls.onVolumeChange = { [weak self] in self?.volume = $0 }
            audio.view = controls
            menu.addItem(audio)
            let output = NSMenuItem(title: outputMenu.title, action: nil, keyEquivalent: "")
            output.submenu = outputMenu
            menu.addItem(output)
            menu.addItem(.separator())
            menu.addItem(setupItem)
            menu.addItem(loginItem)
            menu.addItem(item(String(localized: "Quit"), #selector(quit), key: "q"))
        }
        guard let devices = CoreAudioDevices.all() else { return }
        refreshMenu(devices, iPhoneOnUSB: USBDevices.appleMobileConnected())
    }

    func menuWillOpen(_ menu: NSMenu) {
        meterTimer?.invalidate()
        router.metering = true
        controls.setLevel(0)
        let interval = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? 0.3 : 0.125
        let timer = Timer(timeInterval: interval, target: self, selector: #selector(updateLevel(_:)), userInfo: nil, repeats: true)
        meterTimer = timer
        RunLoop.main.add(timer, forMode: .eventTracking)
    }

    @objc private func updateLevel(_ timer: Timer) {
        controls.setLevel(router.isRunning ? router.meter.takePeak() : 0)
    }

    func menuDidClose(_ menu: NSMenu) {
        meterTimer?.invalidate()
        meterTimer = nil
        router.metering = false
    }

    private func refreshMenu(_ devices: [AudioDevice], iPhoneOnUSB: Bool) {
        let inputs = iPhoneOnUSB ? matchingInputs(devices) : []
        let output = resolveOutput(devices)
        let authorization = AVCaptureDevice.authorizationStatus(for: .audio)
        let playing = enabled && inputs.count == 1 && router.isRunning && router.hasSelectedOutput
            && router.inputID == inputs.first?.id && router.outputID == output?.id && authorization == .authorized

        let waiting = outputName.map { name in String(localized: "Waiting for \(name)") }
        let status: String
        if !enabled {
            status = String(localized: "Off")
        } else if !iPhoneOnUSB {
            status = String(localized: "iPhone not connected")
        } else if inputs.count > 1 {
            status = String(localized: "More than one iPhone audio device is connected")
        } else if inputs.isEmpty && USBDevices.isSharingInternet() {
            status = String(localized: "iPhone is sharing internet over USB")
        } else if inputs.isEmpty {
            status = setupError ?? String(localized: "iPhone audio is not enabled")
        } else if output == nil {
            status = waiting ?? String(localized: "Audio output unavailable")
        } else if authorization == .restricted {
            status = String(localized: "Microphone access restricted")
        } else if authorization != .authorized {
            status = String(localized: "Microphone access needed")
        } else if playing, let input = inputs.first, let output {
            status = "\(input.name) → \(output.name)"
        } else {
            status = failedStart?.message ?? String(localized: "Waiting for iPhone audio")
        }
        statusLine.title = status
        waitingLine.title = waiting ?? ""
        waitingLine.isHidden = !enabled || output != nil || waiting == nil || inputs.count == 1
        micLine.isHidden = !playing
        explanationLine.isHidden = !playing
        playItem.state = enabled ? .on : .off
        let canRequest = authorization == .denied || (authorization == .notDetermined && !automaticSetup)
        permissionItem.isHidden = !(enabled && inputs.count == 1 && output != nil && canRequest)
        enableItem.isHidden = !(enabled && iPhoneOnUSB && inputs.isEmpty)
        setupItem.state = automaticSetup ? .on : .off
        refreshOutputs(devices)

        let service = SMAppService.mainApp.status
        loginItem.title = service == .requiresApproval ? String(localized: "Approve Open at Login…") : String(localized: "Open at Login")
        loginItem.state = service == .enabled ? .on : .off
    }

    private struct OutputOption: Equatable {
        let uid: String?
        let title: String
        let available: Bool
    }

    private var listedOutputs: [OutputOption] = []

    private func refreshOutputs(_ devices: [AudioDevice]) {
        let selected = outputUID
        var options = [OutputOption(uid: nil, title: String(localized: "Follow Mac Output"), available: true)]
        let outputs = devices.filter { $0.outputs > 0 }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        for output in outputs {
            options.append(OutputOption(uid: output.uid, title: output.name, available: true))
        }
        if let selected, let name = outputName, !outputs.contains(where: { $0.uid == selected }) {
            options.append(OutputOption(uid: selected, title: String(localized: "\(name) (Unavailable)"), available: false))
        }
        if listedOutputs != options || outputMenu.numberOfItems != options.count {
            outputMenu.removeAllItems()
            for option in options {
                let choice = item(option.title, #selector(selectOutput(_:)))
                choice.representedObject = option.uid
                choice.isEnabled = option.available
                outputMenu.addItem(choice)
            }
            listedOutputs = options
        }
        for choice in outputMenu.items {
            choice.state = (choice.representedObject as? String) == selected ? .on : .off
        }
    }

    @objc private func selectOutput(_ sender: NSMenuItem) {
        failedStart = nil
        if let uid = sender.representedObject as? String {
            defaults.set(uid, forKey: "outputUID")
            defaults.set(sender.title, forKey: "outputName")
        } else {
            defaults.removeObject(forKey: "outputUID")
            defaults.removeObject(forKey: "outputName")
        }
        sync()
    }

    @objc private func toggleAutomaticSetup() {
        automaticSetup.toggle()
        sync()
    }

    private func item(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key)
        i.target = self
        return i
    }

    @objc private func toggleEnabled() {
        enabled.toggle()
        failedStart = nil
        sync()
    }

    @objc private func enableIPhoneAudio() {
        guard enabled, USBDevices.appleMobileConnected(),
              let devices = CoreAudioDevices.all(), matchingInputs(devices).isEmpty else { return }
        openAudioMIDISetup(sharingInternet: USBDevices.isSharingInternet())
    }

    private func confirmDisconnectingInternet() -> Bool {
        let alert = NSAlert()
        alert.messageText = String(localized: "Turning on iPhone audio will stop internet sharing over USB")
        alert.informativeText = String(localized: "To stay online, first connect your Mac to your iPhone’s Personal Hotspot over Wi-Fi.")
        let cancel = alert.addButton(withTitle: String(localized: "Cancel"))
        alert.addButton(withTitle: String(localized: "Continue"))
        cancel.keyEquivalent = "\u{1b}"
        alert.window.defaultButtonCell = cancel.cell as? NSButtonCell
        if #available(macOS 14, *) {
            NSApp.activate()
        } else {
            NSApp.activate(ignoringOtherApps: true)
        }
        return alert.runModal() == .alertSecondButtonReturn
    }

    private func openAudioMIDISetup(automatic: Bool = false, sharingInternet: Bool = false) {
        guard setupRequest == nil else { return }
        let request = UUID()
        setupRequest = request
        if sharingInternet {
            let confirmed = confirmDisconnectingInternet()
            guard setupRequest == request else { return }
            guard confirmed, enabled, USBDevices.appleMobileConnected(),
                  let devices = CoreAudioDevices.all(), matchingInputs(devices).isEmpty else {
                setupRequest = nil
                return
            }
        }
        AudioMIDISetup.open { [weak self] error in
            guard let self, setupRequest == request else { return }
            setupRequest = nil
            setupError = error
            guard error == nil, enabled, USBDevices.appleMobileConnected() else { return }
            if automatic && !automaticSetup {
                AudioMIDISetup.hide()
                return
            }
            guard let devices = CoreAudioDevices.all() else { return }
            if matchingInputs(devices).isEmpty {
                guard sharingInternet || !USBDevices.isSharingInternet() else {
                    AudioMIDISetup.hide()
                    return
                }
                hint.show()
            } else {
                AudioMIDISetup.hide()
            }
            enablePrompt = sharingInternet ? .confirmedWhileSharing : .shown
        }
    }

    @objc private func toggleLoginItem() {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled: try service.unregister()
            case .notRegistered, .notFound: try service.register()
            case .requiresApproval: SMAppService.openSystemSettingsLoginItems()
            @unknown default: return
            }
        } catch {
            NSAlert(error: error).runModal()
        }
    }

    @objc private func allowMicrophoneAccess() {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .audio) { _ in DispatchQueue.main.async { self.sync() } }
        case .denied:
            NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!)
        default: break
        }
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
