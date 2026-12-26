import Cocoa

final class AudioMenuView: NSView {
    private let slider = NSSlider(value: 100, minValue: 0, maxValue: 100, target: nil, action: nil)
    private let percentage = NSTextField(labelWithString: "")
    private let meter = NSLevelIndicator(frame: .zero)
    var onVolumeChange: ((Int) -> Void)?

    init(volume: Int) {
        super.init(frame: .zero)
        autoresizingMask = [.width]
        let title = String(localized: "iPhone Volume")
        let level = String(localized: "Input Level")
        let titleLabel = addLabel(title)
        let levelLabel = addLabel(level)

        percentage.autoresizingMask = [.minXMargin]
        percentage.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
        percentage.textColor = .secondaryLabelColor
        percentage.alignment = .right
        percentage.setAccessibilityElement(false)
        addSubview(percentage)

        slider.autoresizingMask = [.width]
        slider.isContinuous = true
        slider.target = self
        slider.action = #selector(volumeChanged)
        slider.setAccessibilityLabel(title)
        setVolume(volume)
        addSubview(slider)

        meter.autoresizingMask = [.width]
        meter.levelIndicatorStyle = .continuousCapacity
        meter.minValue = 0
        meter.maxValue = 100
        meter.warningValue = 90
        meter.criticalValue = 100
        meter.isEditable = false
        meter.setAccessibilityLabel(level)
        setLevel(0)
        addSubview(meter)

        let meterHeight = naturalHeight(of: meter)
        let levelRow = NSRect(x: 0, y: 7, width: 272, height: max(levelLabel.frame.height, meterHeight))
        let sliderFrame = NSRect(x: 20, y: levelRow.maxY + 5, width: 232, height: naturalHeight(of: slider))
        let titleY = sliderFrame.maxY + 4
        setFrameSize(NSSize(width: levelRow.width, height: titleY + titleLabel.frame.height + 6))

        levelLabel.setFrameOrigin(NSPoint(x: 20, y: levelRow.midY - levelLabel.frame.height / 2))
        meter.frame = NSRect(x: 124, y: levelRow.midY - meterHeight / 2, width: 126, height: meterHeight)
        slider.frame = sliderFrame
        titleLabel.setFrameOrigin(NSPoint(x: 20, y: titleY))
        percentage.frame = NSRect(x: 194, y: titleY, width: 56, height: titleLabel.frame.height)
    }

    required init?(coder: NSCoder) { return nil }

    private func naturalHeight(of control: NSControl) -> CGFloat {
        let height = control.intrinsicContentSize.height
        return height > 0 ? height : (control.cell?.cellSize.height ?? control.fittingSize.height)
    }

    private func addLabel(_ title: String) -> NSTextField {
        let label = NSTextField(labelWithString: title)
        label.font = .menuFont(ofSize: 13)
        label.sizeToFit()
        label.setAccessibilityElement(false)
        addSubview(label)
        return label
    }

    private func percent(_ value: Int) -> String {
        String(format: NSLocalizedString("%d%%", comment: ""), Int32(value))
    }

    private func setVolume(_ volume: Int) {
        slider.integerValue = volume
        percentage.stringValue = percent(volume)
        slider.setAccessibilityValueDescription(percentage.stringValue)
    }

    @objc private func volumeChanged() {
        let volume = Int(slider.doubleValue.rounded())
        setVolume(volume)
        onVolumeChange?(volume)
    }

    func setLevel(_ peak: Float) {
        let value = peak.isFinite ? Int((min(1, max(0, peak)) * 100).rounded()) : 0
        meter.integerValue = value
        meter.setAccessibilityValueDescription(percent(value))
    }
}
